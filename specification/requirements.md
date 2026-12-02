# Orqestra Mobile

Status: **Confirmed.** Open-source edition of the app; the rules in
`invariants.md` (OM-001 … OM-015) apply unchanged.

## Goal

A phone companion for the Orqestra desktop app (Android and iOS, Flutter).
When you are away from your computer you can see what is happening, answer an
agent that is waiting for permission, send a message to an agent chat, start a
new chat, and capture a quick idea. The phone never runs agents: all execution
stays on your desktops; the phone only reads and writes through an
orqestra-sync server that you run yourself (`orqestra-sync-oss`).

## Out of scope

- Running agents (Claude Code, opencode, pi, Codex) on the phone.
- Any approval other than an agent's tool permission: desktop only.
- Editing entities, domains, projects, tasks, or settings from the phone.
- "Always allow" (a permanent `--allowedTools` rule) from the phone.
- Multi-user / per-entity restricted members (the server does not filter
  records per entity yet; owner/admin only).
- Push notifications.
- Publishing to Play Store / App Store / TestFlight. The app is installed over
  USB from a release build.
- A default or hosted server: there is no built-in host.
- Changing or resetting desktop data outside the existing sync path.

## Actors and flows

Actors: the owner of a sync server (one person, several devices), Orqestra
desktops signed in to the same account, the sync server (Cloudflare Worker,
D1 + R2), and this app.

1. **Sign in.** The user enters the server URL and an email on the phone → the
   server sends a link (the same device-login flow the desktop uses) → the
   phone polls until the link is opened → the phone stores its own device token
   in secure storage and the server URL in app preferences. Before a URL is
   entered the app makes no network request.
2. **Command Center (read).** The phone pulls `GET /v1/records?since=` and
   shows a summary per entity: open inbox items, running runs, latest events,
   projects. Data is cached locally (one JSON file in the app support dir) so
   it stays readable offline.
3. **Inbox.** Inbox items (not approvals). The user can mark read / done;
   changes are pushed with `POST /v1/records` and reach the desktops.
4. **Approve agent permissions.** An agent on a desktop asks for a tool → the
   desktop publishes the request to the server → the phone shows it → the user
   picks Allow once / Deny → the server stores the answer → the desktop holding
   the request picks it up and passes it to the agent. If the desktop already
   answered, stopped, or the request expired, the phone's answer is refused and
   the phone shows the final state.
5. **Message a chat.** The user picks an existing chat and types → the message
   is queued on the server for that chat → the device that last ran the chat
   picks it up and runs an agent turn → the result syncs back and is readable
   on the phone. Messages are never rerouted to another device.
6. **New chat from the phone.** The user picks a project (a work folder
   registered on a desktop) and an agent, and types the first prompt → the
   request is queued for the **executor device** (default: the first signed-in
   desktop; changeable in Settings from the list of signed-in desktops) → that
   device creates the chat, runs the first turn, and the chat syncs like any
   desktop chat.
7. **Quick capture.** The user types a short note (optionally picks an entity)
   → it becomes a new inbox item → it appears in the inbox on every desktop.
8. **Change server.** Settings → Server → confirm → the app signs out, deletes
   the local cache, and returns to the login screen with the old URL prefilled
   for editing.

## Examples

| Input / situation | Expected result |
|---|---|
| First launch | Login screen with an empty server URL field; no request has been made |
| URL `http://sync.example.com` | Refused: https only |
| URL `http://192.168.1.20:8787` in a debug build | Accepted (local `wrangler dev`); refused in a release build |
| Agent on `studio-mac` asks for `Bash: go test ./...`, user taps Allow on the phone | The agent continues; the desktop records the answer with source "mobile"; the desktop's permission card disappears |
| User taps Allow, but Deny was clicked on the desktop 5 seconds earlier | Phone shows "Already answered on the desktop: Denied"; the agent never gets two answers |
| User taps Allow after the desktop turn was stopped | Phone shows "Expired"; no effect |
| User sends "go on, fix the lint" to chat X while `studio-mac` holds chat X's lease | `studio-mac` runs that turn; the reply appears on the phone after sync |
| User messages chat X while no device is online | Message shows "Waiting for device"; it runs when that device is back |
| User starts a new chat in project `acme-billing` with Claude, prompt "find out why the test is flaky" | The executor creates the chat in that project folder and runs the turn; the chat appears on phone and desktop |
| New chat for a project whose folder does not exist on the executor | The device refuses; the phone shows the folder is missing on that device; no agent runs |
| Quick capture "idea: daily summary by email" while offline | Stored locally as "not sent yet"; sent automatically when online; appears once (never twice) in the desktop inbox |
| Phone offline, Command Center opened | Last cached data with a "last synced" time; actions that need the network are disabled or queued |
| Device token revoked / account is not owner/admin | Phone returns to login with a clear message; local cache deleted |
| Server returns a record kind the phone does not know | Ignored without a crash |

## Rules

See `invariants.md`: OM-001 … OM-015, plus the no-default-host rule.

## Related repositories

- `orqestra-oss`: the desktop app. It publishes permission requests to the
  server and picks up answers, queued messages, and new-chat requests.
- `orqestra-sync-oss`: the sync server (Hono on Cloudflare Workers, D1 + R2)
  with the auth, records, chats, sessions, leases, and relay endpoints this app
  calls. The app works with any server that implements the same API.

## Technical

- Flutter with provider, dio, go_router, toastification. No database: the cache
  is one JSON file, no codegen.
- Android and iOS. **Release** builds installed over USB
  (`flutter install --release` / `flutter run --release`). Not published.
  iOS note: with a free Apple ID the provisioning profile expires after 7 days
  and the app must be reinstalled over USB.
- Package/bundle ID: `io.github.algonacci.orqestra` (change it to your own if
  you like). No Apple team is committed; pick yours in Xcode.
- Android release signing reads `android/key.properties` (not committed) and
  falls back to the debug key for local installs.
- i18n is mandatory: every UI string goes through ARB (`app_id.arb`,
  `app_en.arb`), Indonesian default. No hard-coded UI strings.

## Decisions

- Approvals from the phone: agent tool permissions only (Allow once / Deny).
- Messages to an existing chat run on the device that last ran that chat.
- New chats from the phone are allowed and run on the executor device
  (default: the first signed-in desktop).
- No push notifications in this phase; refresh when the app opens and
  periodically while it is in front.
- No default server: the user enters the URL; it is stored with the session,
  and changing it signs out and wipes the cache.
