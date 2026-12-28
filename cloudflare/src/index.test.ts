import { describe, it, expect } from "vitest";
import worker from "./index";

describe("Baladeira API", () => {
  it("exposes a health endpoint without authentication", async () => {
    const response = await worker.fetch(
      new Request("https://api.example.test/health"),
      { DB: {} as D1Database, FIREBASE_PROJECT_ID: "baladeira-v1", APP_ENV: "test" },
    );
    expect(response.status).toBe(200);
    expect(await response.json()).toMatchObject({ ok: true, service: "baladeira-api" });
  });

  it("does not expose admin access before secure provisioning", async () => {
    const response = await worker.fetch(
      new Request("https://api.example.test/v1/admin/overview"),
      { DB: {} as D1Database, FIREBASE_PROJECT_ID: "baladeira-v1" },
    );
    expect(response.status).toBe(503);
  });

  it("rejects unknown routes", async () => {
    const response = await worker.fetch(
      new Request("https://api.example.test/not-a-route"),
      { DB: {} as D1Database, FIREBASE_PROJECT_ID: "baladeira-v1" },
    );
    expect(response.status).toBe(404);
  });
});
