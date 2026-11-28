import { authenticate } from "./auth";
import { fetchMessages, listChannels, parseMessagesRequest } from "./messages";
import { oauthToken } from "./oauth";
import { Env, RelayError } from "./types";

const MAX_BODY_BYTES = 8 * 1024;

function json(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "Content-Type": "application/json", "Cache-Control": "no-store" },
  });
}

async function readJson(request: Request): Promise<unknown> {
  const length = Number(request.headers.get("Content-Length") ?? 0);
  if (length > MAX_BODY_BYTES) throw new RelayError(413, "body_too_large");
  const text = await request.text();
  if (text.length > MAX_BODY_BYTES) throw new RelayError(413, "body_too_large");
  try {
    return JSON.parse(text || "{}");
  } catch {
    throw new RelayError(400, "invalid_json");
  }
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const { pathname } = new URL(request.url);
    try {
      if (request.method === "GET" && pathname === "/v1/health") return json({ ok: true });
      if (request.method === "POST" && pathname === "/v1/oauth/token") return await oauthToken(request, env);
      if (request.method === "GET" && pathname === "/v1/channels") {
        await authenticate(request, env);
        return json({ channels: await listChannels(env) });
      }
      if (request.method === "POST" && pathname === "/v1/messages") {
        const me = await authenticate(request, env);
        const req = parseMessagesRequest(await readJson(request), env);
        return json(await fetchMessages(req, me, env));
      }
      return json({ error: "not_found" }, 404);
    } catch (e) {
      if (e instanceof RelayError) return json({ error: e.code }, e.status);
      // No details and no logging: errors may contain message content.
      return json({ error: "internal" }, 500);
    }
  },
};
