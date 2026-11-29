# Chronicles relay

The only server-side piece of Chronicles: a stateless Cloudflare Worker that reads the office Discord channels on behalf of the app, because a bot token cannot ship inside a mobile app.

- No database, no cache, no logs (`observability` is off, responses are `no-store`).
- Every request is authenticated with the user's own Discord token: the user must be a member of the office server and, if configured, have the required role.
- Only channels in `ALLOWED_CHANNEL_IDS` can be read.
- Only the fields the edition prints leave the relay (see `Message` in `src/types.ts`). Custom filters run on the phone.

## API

| Method | Path | Auth | Purpose |
|---|---|---|---|
| GET | `/v1/health` | none | liveness |
| GET | `/v1/channels` | user token | allowed text channels, for the settings screen |
| POST | `/v1/messages` | user token | latest or pinned messages per channel, plus mentions |
| POST | `/v1/oauth/token` | none | optional sign-in code exchange (only if `DISCORD_CLIENT_SECRET` is set) |

`POST /v1/messages` body:

```json
{
  "channels": [
    { "id": "<channel id>", "after": "<message id>", "limit": 20, "pinned": false }
  ],
  "mentions": { "after": "<message id>" }
}
```

Response: `{ "me": { "id", "roles" }, "channels": [{ "id", "messages": [...] }], "mentions": [...] }`. Errors are `{ "error": "<code>" }` with an HTTP status.

## Setup

1. Discord developer portal: create an application.
   - Bot: enable **Message Content Intent**; invite it to the office server with *View Channels* and *Read Message History* only.
   - OAuth2: scopes `identify guilds.members.read`, redirect `chronicles://auth`. Enable *Public Client* if the app should exchange codes with PKCE alone.
2. Fill `GUILD_ID`, `REQUIRED_ROLE_ID`, `ALLOWED_CHANNEL_IDS` in `wrangler.toml`.
3. `npx wrangler secret put DISCORD_BOT_TOKEN` (and `DISCORD_CLIENT_SECRET` only if Public Client is not available).
4. `npm run deploy`.

### Or entirely from the Cloudflare dashboard

1. `npm run bundle` → `dist/index.js` (one file, no secrets inside).
2. dash.cloudflare.com → Workers & Pages → Create → Worker, name `chronicles-relay` → Deploy → Edit code: replace everything with `dist/index.js` → Deploy.
3. Worker → Settings → Variables and Secrets: `GUILD_ID`, `REQUIRED_ROLE_ID`, `ALLOWED_CHANNEL_IDS`, `DISCORD_CLIENT_ID` as text; `DISCORD_BOT_TOKEN` as secret.
4. Worker → Settings → Observability: leave logs and traces off.

## Development

```sh
npm install
npm test        # vitest, Discord is mocked
npm run typecheck
npm run dev     # local worker; secrets go in .dev.vars (git-ignored)
```
