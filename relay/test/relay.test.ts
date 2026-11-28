import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import worker from "../src/index";
import type { Env, RawMessage } from "../src/types";

const API = "https://discord.test/api";
const GUILD = "100000000000000001";
const ROLE = "200000000000000001";
const ME = "300000000000000001";
const CH_A = "400000000000000001";
const CH_B = "400000000000000002";
const CH_SECRET = "400000000000000009";

const env: Env = {
  DISCORD_BOT_TOKEN: "bot-token",
  GUILD_ID: GUILD,
  REQUIRED_ROLE_ID: ROLE,
  ALLOWED_CHANNEL_IDS: `${CH_A}, ${CH_B}`,
  DISCORD_API: API,
};

function msg(id: string, channel: string, extra: Partial<RawMessage> = {}): RawMessage & Record<string, unknown> {
  return {
    id,
    type: 0,
    channel_id: channel,
    author: { id: "500000000000000001", username: "giulia", global_name: "Giulia" },
    content: `message ${id}`,
    timestamp: "2026-11-29T08:00:00.000Z",
    edited_timestamp: null,
    pinned: false,
    mentions: [],
    mention_roles: [],
    mention_everyone: false,
    reactions: [{ count: 2 }, { count: 1 }],
    attachments: [{}],
    // fields that must never leave the relay
    embeds: [{ title: "x" }],
    member: { nick: "secret" },
    ...extra,
  };
}

type Route = (url: URL, init: RequestInit) => Response | Promise<Response>;
let routes: Record<string, Route>;
let calls: { url: string; init: RequestInit }[];

const ok = (data: unknown) => new Response(JSON.stringify(data), { status: 200 });
const status = (code: number, data: unknown = {}) => new Response(JSON.stringify(data), { status: code });

beforeEach(() => {
  calls = [];
  routes = {
    [`/users/@me/guilds/${GUILD}/member`]: () => ok({ user: { id: ME }, roles: [ROLE] }),
  };
  vi.stubGlobal("fetch", async (input: string, init: RequestInit = {}) => {
    const url = new URL(input);
    calls.push({ url: input, init });
    const route = routes[url.pathname.replace("/api", "")];
    if (!route) return status(404);
    return route(url, init);
  });
});
afterEach(() => vi.unstubAllGlobals());

const call = (path: string, init: RequestInit = {}) => worker.fetch(new Request(`https://relay.test${path}`, init), env);
const authed = (path: string, body?: unknown) =>
  call(path, {
    method: body === undefined ? "GET" : "POST",
    headers: { Authorization: "Bearer user-token", "Content-Type": "application/json" },
    body: body === undefined ? undefined : JSON.stringify(body),
  });

describe("relay", () => {
  it("answers health checks without auth", async () => {
    const res = await call("/v1/health");
    expect(res.status).toBe(200);
    expect(await res.json()).toEqual({ ok: true });
  });

  it("never lets responses be cached", async () => {
    const res = await call("/v1/health");
    expect(res.headers.get("Cache-Control")).toBe("no-store");
  });

  it("rejects requests without a token", async () => {
    const res = await call("/v1/channels");
    expect(res.status).toBe(401);
    expect(await res.json()).toEqual({ error: "missing_token" });
  });

  it("rejects users outside the office server", async () => {
    routes[`/users/@me/guilds/${GUILD}/member`] = () => status(404, { code: 10004 });
    const res = await authed("/v1/channels");
    expect(res.status).toBe(403);
    expect(await res.json()).toEqual({ error: "not_a_member" });
  });

  it("rejects members without the required role", async () => {
    routes[`/users/@me/guilds/${GUILD}/member`] = () => ok({ user: { id: ME }, roles: [] });
    const res = await authed("/v1/channels");
    expect(res.status).toBe(403);
    expect(await res.json()).toEqual({ error: "missing_role" });
  });

  it("verifies the user with their own token, and reads channels with the bot token", async () => {
    routes[`/guilds/${GUILD}/channels`] = () =>
      ok([
        { id: CH_B, name: "rilasci", type: 0, position: 2 },
        { id: CH_A, name: "annunci", type: 5, position: 1 },
        { id: CH_SECRET, name: "direzione", type: 0, position: 0 },
        { id: "400000000000000003", name: "voce", type: 2, position: 3 },
      ]);
    const res = await authed("/v1/channels");
    expect(await res.json()).toEqual({ channels: [{ id: CH_A, name: "annunci" }, { id: CH_B, name: "rilasci" }] });
    const auths = calls.map((c) => (c.init.headers as Record<string, string>).Authorization);
    expect(auths).toEqual(["Bearer user-token", "Bot bot-token"]);
  });

  it("refuses channels outside the allowlist", async () => {
    const res = await authed("/v1/messages", { channels: [{ id: CH_SECRET }] });
    expect(res.status).toBe(403);
    expect(await res.json()).toEqual({ error: "channel_not_allowed" });
  });

  it("validates ids and limits", async () => {
    expect((await authed("/v1/messages", { channels: [{ id: "abc" }] })).status).toBe(400);
    expect((await authed("/v1/messages", { channels: [{ id: CH_A, after: "1; drop" }] })).status).toBe(400);
    expect((await authed("/v1/messages", { channels: [{ id: CH_A, limit: 0 }] })).status).toBe(400);
  });

  it("returns only new user messages, with the minimal fields", async () => {
    routes[`/channels/${CH_A}/messages`] = (url) => {
      expect(url.searchParams.get("limit")).toBe("3");
      return ok([
        msg("600000000000000005", CH_A, { mentions: [{ id: ME }] }),
        msg("600000000000000004", CH_A, { type: 7 }), // member joined: skipped
        msg("600000000000000002", CH_A), // older than `after`: skipped
      ]);
    };
    const res = await authed("/v1/messages", { channels: [{ id: CH_A, after: "600000000000000003", limit: 3 }] });
    const body = (await res.json()) as { me: unknown; channels: { messages: Record<string, unknown>[] }[] };
    expect(body.me).toEqual({ id: ME, roles: [ROLE] });
    const messages = body.channels[0]!.messages;
    expect(messages).toEqual([
      {
        id: "600000000000000005",
        channelId: CH_A,
        author: { id: "500000000000000001", name: "Giulia", bot: false },
        content: "message 600000000000000005",
        timestamp: "2026-11-29T08:00:00.000Z",
        editedTimestamp: null,
        pinned: false,
        mentionsMe: true,
        reactions: 3,
        attachments: 1,
      },
    ]);
  });

  it("caps the limit at 50", async () => {
    routes[`/channels/${CH_A}/messages`] = (url) => {
      expect(url.searchParams.get("limit")).toBe("50");
      return ok([]);
    };
    expect((await authed("/v1/messages", { channels: [{ id: CH_A, limit: 500 }] })).status).toBe(200);
  });

  it("reads pinned messages, falling back to the old endpoint", async () => {
    routes[`/channels/${CH_A}/pins`] = () => ok([msg("600000000000000007", CH_A, { pinned: true })]);
    const res = await authed("/v1/messages", { channels: [{ id: CH_A, pinned: true }] });
    const body = (await res.json()) as { channels: { messages: { id: string; pinned: boolean }[] }[] };
    expect(body.channels[0]!.messages.map((m) => [m.id, m.pinned])).toEqual([["600000000000000007", true]]);
  });

  it("collects mentions of the user or their roles across allowed channels", async () => {
    routes[`/channels/${CH_A}/messages`] = () =>
      ok([msg("600000000000000010", CH_A, { mention_roles: [ROLE] }), msg("600000000000000009", CH_A)]);
    routes[`/channels/${CH_B}/messages`] = () =>
      ok([msg("600000000000000011", CH_B, { mentions: [{ id: ME }] }), msg("600000000000000001", CH_B, { mentions: [{ id: ME }] })]);
    const res = await authed("/v1/messages", { mentions: { after: "600000000000000005" } });
    const body = (await res.json()) as { mentions: { id: string }[] };
    expect(body.mentions.map((m) => m.id)).toEqual(["600000000000000011", "600000000000000010"]);
  });

  it("retries once on a short rate limit", async () => {
    let n = 0;
    routes[`/channels/${CH_A}/messages`] = () => (n++ === 0 ? status(429, { retry_after: 0.01 }) : ok([]));
    expect((await authed("/v1/messages", { channels: [{ id: CH_A }] })).status).toBe(200);
    expect(n).toBe(2);
  });

  it("fails fast on a long rate limit", async () => {
    routes[`/channels/${CH_A}/messages`] = () => status(429, { retry_after: 30 });
    const res = await authed("/v1/messages", { channels: [{ id: CH_A }] });
    expect(res.status).toBe(503);
  });

  it("keeps the token exchange disabled unless configured", async () => {
    const res = await call("/v1/oauth/token", { method: "POST", body: "{}" });
    expect(res.status).toBe(404);
  });

  it("forwards the token exchange with the client secret when configured", async () => {
    routes["/oauth2/token"] = (_url, init) => {
      expect((init.headers as Record<string, string>).Authorization).toBe(`Basic ${btoa("client:secret")}`);
      expect(String(init.body)).toContain("code_verifier=v");
      return ok({ access_token: "a", refresh_token: "r" });
    };
    const res = await worker.fetch(
      new Request("https://relay.test/v1/oauth/token", {
        method: "POST",
        body: JSON.stringify({ grant_type: "authorization_code", code: "c", code_verifier: "v", redirect_uri: "chronicles://auth" }),
      }),
      { ...env, DISCORD_CLIENT_ID: "client", DISCORD_CLIENT_SECRET: "secret" },
    );
    expect(await res.json()).toEqual({ access_token: "a", refresh_token: "r" });
  });

  it("does not leak internal errors", async () => {
    routes[`/channels/${CH_A}/messages`] = () => {
      throw new Error("boom: secret content");
    };
    const res = await authed("/v1/messages", { channels: [{ id: CH_A }] });
    expect(res.status).toBe(500);
    expect(await res.json()).toEqual({ error: "internal" });
  });
});
