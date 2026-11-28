import { api } from "./discord";
import { Env, RelayError } from "./types";

/**
 * Optional sign-in code exchange, for when Discord requires the client secret.
 * Forwards the exchange and returns Discord's answer as is; nothing is kept.
 */
export async function oauthToken(request: Request, env: Env): Promise<Response> {
  if (!env.DISCORD_CLIENT_SECRET || !env.DISCORD_CLIENT_ID) throw new RelayError(404, "not_enabled");
  const body = (await request.json().catch(() => null)) as Record<string, unknown> | null;
  if (!body) throw new RelayError(400, "invalid_body");

  const form = new URLSearchParams();
  if (body.grant_type === "authorization_code") {
    for (const key of ["code", "code_verifier", "redirect_uri"]) {
      if (typeof body[key] !== "string" || !body[key]) throw new RelayError(400, `invalid_${key}`);
      form.set(key, body[key] as string);
    }
  } else if (body.grant_type === "refresh_token") {
    if (typeof body.refresh_token !== "string" || !body.refresh_token) throw new RelayError(400, "invalid_refresh_token");
    form.set("refresh_token", body.refresh_token);
  } else {
    throw new RelayError(400, "invalid_grant_type");
  }
  form.set("grant_type", body.grant_type);

  const res = await fetch(`${api(env)}/oauth2/token`, {
    method: "POST",
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
      Authorization: `Basic ${btoa(`${env.DISCORD_CLIENT_ID}:${env.DISCORD_CLIENT_SECRET}`)}`,
    },
    body: form,
  });
  return new Response(res.body, {
    status: res.status,
    headers: { "Content-Type": "application/json", "Cache-Control": "no-store" },
  });
}
