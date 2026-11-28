import { Env, RelayError } from "./types";

const DEFAULT_API = "https://discord.com/api/v10";
const USER_AGENT = "DiscordBot (chronicles-relay, 1.0)";
/** Wait for a rate limit only if it is this short; otherwise fail fast. */
const MAX_RETRY_WAIT_S = 2;

export const api = (env: Env) => env.DISCORD_API ?? DEFAULT_API;
export const bot = (env: Env) => `Bot ${env.DISCORD_BOT_TOKEN}`;

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

/** GET/POST a Discord endpoint and return its JSON, mapping failures to relay errors. */
export async function discord<T>(env: Env, path: string, authorization: string, init: RequestInit = {}, retried = false): Promise<T> {
  const res = await fetch(`${api(env)}${path}`, {
    ...init,
    headers: { ...(init.headers as Record<string, string> | undefined), Authorization: authorization, "User-Agent": USER_AGENT },
  });
  if (res.status === 429 && !retried) {
    const body = (await res.json().catch(() => ({}))) as { retry_after?: number };
    const wait = Number(body.retry_after ?? res.headers.get("retry-after") ?? MAX_RETRY_WAIT_S + 1);
    if (wait <= MAX_RETRY_WAIT_S) {
      await sleep(wait * 1000);
      return discord<T>(env, path, authorization, init, true);
    }
  }
  if (res.status === 429) throw new RelayError(503, "rate_limited");
  if (res.status === 401) throw new RelayError(401, "unauthorized");
  if (res.status === 403) throw new RelayError(403, "forbidden");
  if (res.status === 404) throw new RelayError(404, "not_found");
  if (!res.ok) throw new RelayError(502, "upstream_error");
  return (await res.json()) as T;
}
