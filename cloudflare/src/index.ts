import { jwtVerify, createRemoteJWKSet } from "jose";

interface Env {
  DB: D1Database;
  FIREBASE_PROJECT_ID: string;
  APP_ENV?: string;
  CREATOR_UID?: string;
  CREATOR_ACCESS_SECRET?: string;
}

interface AuthUser {
  uid: string;
  email: string;
  name: string;
  picture: string | null;
}

const firebaseKeys = createRemoteJWKSet(
  new URL("https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com"),
);

function json(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "cache-control": "no-store",
      "access-control-allow-origin": "*",
      "access-control-allow-headers": "authorization, content-type, x-creator-key",
      "access-control-allow-methods": "GET, POST, OPTIONS",
    },
  });
}

async function authenticate(request: Request, env: Env): Promise<AuthUser | null> {
  const header = request.headers.get("authorization");
  if (!header?.startsWith("Bearer ")) return null;
  const token = header.slice(7);
  try {
    const { payload } = await jwtVerify(token, firebaseKeys, {
      issuer: `https://securetoken.google.com/${env.FIREBASE_PROJECT_ID}`,
      audience: env.FIREBASE_PROJECT_ID,
      algorithms: ["RS256"],
    });
    if (typeof payload.sub !== "string" || !payload.sub) return null;
    return {
      uid: payload.sub,
      email: typeof payload.email === "string" ? payload.email : "",
      name: typeof payload.name === "string" ? payload.name : "Jogador",
      picture: typeof payload.picture === "string" ? payload.picture : null,
    };
  } catch {
    return null;
  }
}

async function requireUser(request: Request, env: Env): Promise<AuthUser | Response> {
  const user = await authenticate(request, env);
  return user ?? json({ error: "unauthorized", message: "Faça login novamente." }, 401);
}

function constantTimeEqual(a: string, b: string): boolean {
  let mismatch = a.length ^ b.length;
  const length = Math.max(a.length, b.length);
  for (let i = 0; i < length; i += 1) {
    mismatch |= (a.charCodeAt(i) || 0) ^ (b.charCodeAt(i) || 0);
  }
  return mismatch === 0;
}

async function requireCreator(request: Request, env: Env): Promise<AuthUser | Response> {
  if (!env.CREATOR_UID || !env.CREATOR_ACCESS_SECRET) {
    return json({ error: "creator_access_not_configured" }, 503);
  }

  const user = await authenticate(request, env);
  if (!user) return json({ error: "unauthorized", message: "Faça login novamente." }, 401);
  if (user.uid !== env.CREATOR_UID) return json({ error: "forbidden" }, 403);

  const now = Math.floor(Date.now() / 1000);
  const attempts = await env.DB.prepare(
    "SELECT COUNT(*) AS total FROM creator_login_attempts WHERE uid = ? AND attempted_at >= ? AND success = 0",
  ).bind(user.uid, now - 15 * 60).first<{ total: number }>();

  if ((attempts?.total ?? 0) >= 5) return json({ error: "too_many_attempts" }, 429);

  const suppliedSecret = request.headers.get("x-creator-key") ?? "";
  const valid = constantTimeEqual(suppliedSecret, env.CREATOR_ACCESS_SECRET);
  await env.DB.prepare(
    "INSERT INTO creator_login_attempts (id, uid, attempted_at, success) VALUES (?, ?, ?, ?)",
  ).bind(crypto.randomUUID(), user.uid, now, valid ? 1 : 0).run();

  if (!valid) return json({ error: "creator_authentication_failed" }, 403);
  return user;
}

function isResponse(value: AuthUser | Response): value is Response {
  return value instanceof Response;
}

async function handle(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url);
  if (request.method === "OPTIONS") return json({ ok: true });
  if (url.pathname === "/health" && request.method === "GET") {
    return json({ ok: true, service: "baladeira-api", environment: env.APP_ENV ?? "unknown" });
  }

  if (url.pathname === "/v1/me" && request.method === "GET") {
    const auth = await requireUser(request, env);
    if (isResponse(auth)) return auth;
    const row = await env.DB.prepare(
      "SELECT uid, email, display_name, photo_url, available_points, created_at FROM users WHERE uid = ?",
    ).bind(auth.uid).first();
    return json({
      authenticated: true,
      profile: row ? {
        uid: row.uid,
        email: row.email,
        displayName: row.display_name,
        photoUrl: row.photo_url,
        availablePoints: row.available_points,
        createdAt: row.created_at,
      } : null,
    });
  }

  if (url.pathname === "/v1/profile" && request.method === "POST") {
    const auth = await requireUser(request, env);
    if (isResponse(auth)) return auth;

    // Profile creation is idempotent. The client cannot choose the initial balance.
    await env.DB.prepare(
      `INSERT OR IGNORE INTO users (uid, email, display_name, photo_url, available_points)
       VALUES (?, ?, ?, ?, 1000)`,
    ).bind(auth.uid, auth.email, auth.name.slice(0, 60) || "Jogador", auth.picture).run();

    const profile = await env.DB.prepare(
      "SELECT uid, email, display_name, photo_url, available_points, created_at FROM users WHERE uid = ?",
    ).bind(auth.uid).first();
    return json({
      created: true,
      profile: profile ? {
        uid: profile.uid,
        email: profile.email,
        displayName: profile.display_name,
        photoUrl: profile.photo_url,
        availablePoints: profile.available_points,
        createdAt: profile.created_at,
      } : null,
    }, 201);
  }


  if (url.pathname === "/v1/wallet" && request.method === "GET") {
    const auth = await requireUser(request, env);
    if (isResponse(auth)) return auth;
    const [user, transactions] = await Promise.all([
      env.DB.prepare(
        "SELECT available_points FROM users WHERE uid = ?",
      ).bind(auth.uid).first<{ available_points: number }>(),
      env.DB.prepare(
        "SELECT id, type, amount, balance_after, reference_id, reason, created_at FROM point_transactions WHERE user_id = ? ORDER BY created_at DESC LIMIT 50",
      ).bind(auth.uid).all(),
    ]);
    if (!user) return json({ error: "profile_not_found" }, 404);
    return json({
      availablePoints: user.available_points,
      transactions: transactions.results,
    });
  }

  if (url.pathname === "/v1/predictions" && request.method === "GET") {
    const auth = await requireUser(request, env);
    if (isResponse(auth)) return auth;
    const result = await env.DB.prepare(
      `SELECT p.id, p.match_id, p.selection, p.stake, p.frozen_probability,
              p.frozen_odds, p.status, p.created_at, p.settled_at,
              a.display_name AS player_a, b.display_name AS player_b
       FROM predictions p
       JOIN matches m ON m.id = p.match_id
       JOIN players a ON a.id = m.player_a_id
       JOIN players b ON b.id = m.player_b_id
       WHERE p.user_id = ?
       ORDER BY p.created_at DESC LIMIT 100`,
    ).bind(auth.uid).all();
    return json({ predictions: result.results });
  }

  if (url.pathname === "/v1/players" && request.method === "GET") {
    const auth = await requireUser(request, env);
    if (isResponse(auth)) return auth;
    const result = await env.DB.prepare(
      "SELECT id, display_name, photo_url, rating, matches_played, wins, losses, draws FROM players WHERE active = 1 ORDER BY rating DESC LIMIT 100",
    ).all();
    return json({ players: result.results });
  }

  if (url.pathname === "/v1/matches" && request.method === "GET") {
    const auth = await requireUser(request, env);
    if (isResponse(auth)) return auth;
    const result = await env.DB.prepare(
      `SELECT m.id, m.status, m.scheduled_at, a.display_name AS player_a,
              b.display_name AS player_b, m.result
       FROM matches m
       JOIN players a ON a.id = m.player_a_id
       JOIN players b ON b.id = m.player_b_id
       ORDER BY m.scheduled_at DESC LIMIT 100`,
    ).all();
    return json({ matches: result.results });
  }

  if (url.pathname === "/v1/admin/overview" && request.method === "GET") {
    const admin = await requireCreator(request, env);
    if (isResponse(admin)) return admin;
    const [users, matches, fund] = await Promise.all([
      env.DB.prepare("SELECT COUNT(*) AS total FROM users").first(),
      env.DB.prepare("SELECT status, COUNT(*) AS total FROM matches GROUP BY status").all(),
      env.DB.prepare("SELECT name, description, active, retention_rate, accumulated_points FROM bonus_fund LIMIT 1").first(),
    ]);
    return json({ creator: { uid: admin.uid }, users: users?.total ?? 0, matches: matches?.results ?? [], bonusFund: fund ?? null });
  }

  if (url.pathname.startsWith("/v1/admin")) {
    return json({ error: "not_found" }, 404);
  }

  return json({ error: "not_found" }, 404);
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    try {
      return await handle(request, env);
    } catch {
      // Do not leak SQL, tokens, or internal errors to clients.
      return json({ error: "internal_error", message: "Serviço temporariamente indisponível." }, 500);
    }
  },
};
