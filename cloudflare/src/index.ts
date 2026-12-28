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
      "access-control-allow-headers": "authorization, content-type",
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
    return json({ authenticated: true, profile: row ?? null });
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
    return json({ created: true, profile }, 201);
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

  // Administrative routes are deliberately not exposed until creator UID,
  // server-side secret provisioning, and audited authorization are configured.
  if (url.pathname.startsWith("/v1/admin")) {
    return json({ error: "admin_not_configured", message: "Acesso do criador ainda não foi provisionado com segurança." }, 503);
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
