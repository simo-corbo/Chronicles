import { discord } from "./discord";
import { Env, Me, RelayError } from "./types";

const BEARER = /^Bearer\s+([A-Za-z0-9._~+/-]+=*)$/;

/**
 * Checks, on every request, that the caller's Discord token belongs to a member
 * of the office server with the required role. Nothing is cached or stored.
 * Needs the OAuth scope `guilds.members.read`.
 */
export async function authenticate(request: Request, env: Env): Promise<Me> {
  const token = BEARER.exec(request.headers.get("Authorization") ?? "")?.[1];
  if (!token) throw new RelayError(401, "missing_token");

  let member: { user?: { id: string }; roles?: string[] };
  try {
    member = await discord(env, `/users/@me/guilds/${env.GUILD_ID}/member`, `Bearer ${token}`);
  } catch (e) {
    // Discord answers 404 (unknown guild) when the user is not in the server.
    if (e instanceof RelayError && (e.status === 404 || e.status === 403)) throw new RelayError(403, "not_a_member");
    throw e;
  }
  if (!member.user?.id) throw new RelayError(502, "upstream_error");
  const roles = member.roles ?? [];
  if (env.REQUIRED_ROLE_ID && !roles.includes(env.REQUIRED_ROLE_ID)) throw new RelayError(403, "missing_role");
  return { id: member.user.id, roles };
}
