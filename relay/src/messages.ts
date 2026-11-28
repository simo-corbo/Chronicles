import { bot, discord } from "./discord";
import { Env, Me, Message, RawMessage, RelayError } from "./types";

const SNOWFLAKE = /^\d{17,20}$/;
const MAX_CHANNELS = 10;
const DEFAULT_LIMIT = 20;
const MAX_LIMIT = 50;
const MAX_MENTIONS = 20;
/** Regular messages and replies; joins, pins and other system events are skipped. */
const USER_MESSAGE_TYPES = new Set([0, 19]);
/** Text and announcement channels. */
const TEXT_CHANNEL_TYPES = new Set([0, 5]);

export interface ChannelRequest {
  id: string;
  /** Only messages newer than this id (e.g. the last edition). */
  after?: string;
  limit: number;
  /** Pinned messages instead of the latest ones. */
  pinned: boolean;
}

export interface MessagesRequest {
  channels: ChannelRequest[];
  mentions?: { after?: string };
}

export function allowedChannels(env: Env): Set<string> {
  return new Set(env.ALLOWED_CHANNEL_IDS.split(",").map((s) => s.trim()).filter((s) => SNOWFLAKE.test(s)));
}

const isNewer = (id: string, after?: string) => !after || BigInt(id) > BigInt(after);

export function mentionsMe(m: RawMessage, me: Me): boolean {
  return m.mention_everyone || m.mentions.some((u) => u.id === me.id) || m.mention_roles.some((r) => me.roles.includes(r));
}

/** Keeps only what the edition prints: no avatars, embeds, emails or other metadata. */
export function shape(m: RawMessage, me: Me): Message {
  return {
    id: m.id,
    channelId: m.channel_id,
    author: { id: m.author.id, name: m.author.global_name || m.author.username, bot: Boolean(m.author.bot) },
    content: m.content,
    timestamp: m.timestamp,
    editedTimestamp: m.edited_timestamp,
    pinned: m.pinned,
    mentionsMe: mentionsMe(m, me),
    reactions: (m.reactions ?? []).reduce((sum, r) => sum + r.count, 0),
    attachments: (m.attachments ?? []).length,
  };
}

function snowflake(value: unknown, field: string): string | undefined {
  if (value === undefined || value === null) return undefined;
  if (typeof value !== "string" || !SNOWFLAKE.test(value)) throw new RelayError(400, `invalid_${field}`);
  return value;
}

export function parseMessagesRequest(body: unknown, env: Env): MessagesRequest {
  if (typeof body !== "object" || body === null) throw new RelayError(400, "invalid_body");
  const { channels = [], mentions } = body as { channels?: unknown; mentions?: unknown };
  if (!Array.isArray(channels) || channels.length > MAX_CHANNELS) throw new RelayError(400, "invalid_channels");
  const allowed = allowedChannels(env);
  const parsed = channels.map((c): ChannelRequest => {
    if (typeof c !== "object" || c === null) throw new RelayError(400, "invalid_channels");
    const { id, after, limit, pinned } = c as Record<string, unknown>;
    const channelId = snowflake(id, "channel");
    if (!channelId) throw new RelayError(400, "invalid_channel");
    if (!allowed.has(channelId)) throw new RelayError(403, "channel_not_allowed");
    const n = limit === undefined ? DEFAULT_LIMIT : Number(limit);
    if (!Number.isInteger(n) || n < 1) throw new RelayError(400, "invalid_limit");
    return { id: channelId, after: snowflake(after, "after"), limit: Math.min(n, MAX_LIMIT), pinned: pinned === true };
  });
  let mentionsRequest: MessagesRequest["mentions"];
  if (mentions !== undefined && mentions !== null && mentions !== false) {
    const after = typeof mentions === "object" ? (mentions as { after?: unknown }).after : undefined;
    mentionsRequest = { after: snowflake(after, "after") };
  }
  return { channels: parsed, mentions: mentionsRequest };
}

async function latest(env: Env, channelId: string, limit: number): Promise<RawMessage[]> {
  return discord<RawMessage[]>(env, `/channels/${channelId}/messages?limit=${limit}`, bot(env));
}

async function pins(env: Env, channelId: string, limit: number): Promise<RawMessage[]> {
  try {
    const page = await discord<{ items: { message: RawMessage }[] }>(env, `/channels/${channelId}/messages/pins?limit=${limit}`, bot(env));
    return page.items.map((i) => i.message);
  } catch (e) {
    // Older API surface.
    if (e instanceof RelayError && e.status === 404) return (await discord<RawMessage[]>(env, `/channels/${channelId}/pins`, bot(env))).slice(0, limit);
    throw e;
  }
}

/**
 * Reads the requested channels with the bot token and returns the shaped messages.
 * Messages only pass through memory for the length of the request.
 */
export async function fetchMessages(req: MessagesRequest, me: Me, env: Env) {
  const channels = await Promise.all(
    req.channels.map(async (c) => {
      const raw = c.pinned ? await pins(env, c.id, c.limit) : await latest(env, c.id, c.limit);
      const messages = raw
        .filter((m) => USER_MESSAGE_TYPES.has(m.type) && isNewer(m.id, c.after))
        .map((m) => shape(m, me));
      return { id: c.id, messages };
    }),
  );

  let mentions: Message[] = [];
  if (req.mentions) {
    const after = req.mentions.after;
    const perChannel = await Promise.all([...allowedChannels(env)].slice(0, MAX_CHANNELS).map((id) => latest(env, id, MAX_LIMIT)));
    mentions = perChannel
      .flat()
      .filter((m) => USER_MESSAGE_TYPES.has(m.type) && isNewer(m.id, after) && mentionsMe(m, me))
      .sort((a, b) => (BigInt(b.id) > BigInt(a.id) ? 1 : -1))
      .slice(0, MAX_MENTIONS)
      .map((m) => shape(m, me));
  }
  return { me, channels, mentions };
}

/** Allowed text channels, for the settings screen. */
export async function listChannels(env: Env) {
  const all = await discord<{ id: string; name: string; type: number; position: number }[]>(env, `/guilds/${env.GUILD_ID}/channels`, bot(env));
  const allowed = allowedChannels(env);
  return all
    .filter((c) => allowed.has(c.id) && TEXT_CHANNEL_TYPES.has(c.type))
    .sort((a, b) => a.position - b.position)
    .map(({ id, name }) => ({ id, name }));
}
