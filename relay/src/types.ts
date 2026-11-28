export interface Env {
  DISCORD_BOT_TOKEN: string;
  GUILD_ID: string;
  /** Role required to use the app; empty means any member of the server. */
  REQUIRED_ROLE_ID?: string;
  /** Comma-separated channel ids the app may read. */
  ALLOWED_CHANNEL_IDS: string;
  DISCORD_CLIENT_ID?: string;
  /** Optional: enables the sign-in code exchange through the relay. */
  DISCORD_CLIENT_SECRET?: string;
  /** Override for tests. */
  DISCORD_API?: string;
}

/** The signed-in user, as far as the relay needs to know. */
export interface Me {
  id: string;
  roles: string[];
}

/** The only message fields that ever leave the relay. */
export interface Message {
  id: string;
  channelId: string;
  author: { id: string; name: string; bot: boolean };
  content: string;
  timestamp: string;
  editedTimestamp: string | null;
  pinned: boolean;
  mentionsMe: boolean;
  reactions: number;
  attachments: number;
}

/** Subset of Discord's message object that the relay reads. */
export interface RawMessage {
  id: string;
  type: number;
  channel_id: string;
  author: { id: string; username: string; global_name?: string | null; bot?: boolean };
  content: string;
  timestamp: string;
  edited_timestamp: string | null;
  pinned: boolean;
  mentions: { id: string }[];
  mention_roles: string[];
  mention_everyone: boolean;
  reactions?: { count: number }[];
  attachments?: unknown[];
}

export class RelayError extends Error {
  constructor(public readonly status: number, public readonly code: string) {
    super(code);
  }
}
