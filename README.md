<p align="center">
  <img src="assets/launcher/icon.png" alt="Orqestra" width="112" height="112">
</p>

<h1 align="center">Orqestra Mobile</h1>

<p align="center">
  Orqestra on your phone: approve agent tool calls, message and start chats on
  your desktop. Flutter, iOS + Android.
</p>

## What it is

A companion app for the [Orqestra](https://github.com/algonacci/orqestra-oss)
desktop app. While you are away from your computer you can:

- see what your agents are doing (Command Center: active runs, approvals, and projects per entity);
- answer an agent that waits for permission (**Allow once** / **Deny**);
- send a message to an existing chat, or start a project chat from the Command Center;
- read Inbox items in order of urgency and capture quick notes offline.

At widths of 600 dp and up, the chat and Inbox screens show the list beside
the selected item. Chat drafts stay in place while you fold or unfold the device.

The phone never runs agents. Every turn runs on one of your desktops; the phone
only talks to a sync server that **you** run. There is no default server and no
hosted service.

## The three repositories

| Repository | Role |
|---|---|
| [`orqestra-oss`](https://github.com/algonacci/orqestra-oss) | The desktop app (Go + MyGo). Runs the agents, publishes permission requests, picks up messages and new-chat requests from the phone. |
| `orqestra-sync-oss` | The sync server: a Cloudflare Worker (Hono, D1, R2) you deploy to your own account. Email sign-in, records, chats, leases, and the relay between phone and desktop. |
| `orqestra-mobile-oss` (this repo) | The phone app. |

```
phone  ──https──▶  your orqestra-sync server  ◀──https──  desktop(s)
```

Set up the server first (see its README), sign in on a desktop, then sign in
on the phone with the same email.

## Build

Requires Flutter (stable, Dart ≥ 3.10).

```sh
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

Look at the screens without a server (debug only, synthetic data):

```sh
flutter run --dart-define=ORQ_DEMO=1
```

## Install on your phone (release build over USB)

The app is not published to any store. Build a release and install it over a
cable.

### Android

1. Enable Developer options and USB debugging, connect the phone.
2. Run:

   ```sh
   flutter devices
   flutter run --release -d <device-id>      # or: flutter install --release -d <device-id>
   ```

Release signing: create `android/key.properties` (it is gitignored, never
commit it):

```properties
storeFile=/absolute/path/to/your-release.jks
storePassword=...
keyAlias=...
keyPassword=...
```

When the file is missing, release builds are signed with the debug key. That is
fine for installing on your own phone, not for distributing an APK.

### iOS

1. Connect the iPhone and open `ios/Runner.xcworkspace` in Xcode once.
2. Runner → Signing & Capabilities: pick **your own** Apple team. No team is
   committed in this repo. If the bundle ID `io.github.algonacci.orqestra` is
   taken for your team, change it to your own (also for `RunnerTests`).
3. Enable Developer Mode on the iPhone, then:

   ```sh
   flutter run --release -d <device-id>
   ```

With a free Apple ID the provisioning profile lasts **7 days**; after that,
reinstall over USB. A paid Apple Developer account lasts a year.

## Server URL

On first launch the login screen asks for the **server URL** and your
**email**. Until a URL is entered the app makes no network request at all.

- Use the URL of your deployed Worker, e.g. `https://sync.example.com`.
- Only `https://` is accepted. In **debug** builds plain `http://` is allowed
  for localhost and private LAN addresses (`127.0.0.1`, `10.x`, `192.168.x`,
  `172.16–31.x`, `*.local`, `10.0.2.2` for the Android emulator) so you can
  point at `wrangler dev`.
- The URL is stored in app preferences with the session; the device token is
  kept in Keychain/Keystore.
- Settings → Server changes it: you are signed out, the local cache is
  deleted, and you sign in again against the new URL.

The executor for new chats defaults to the first desktop signed in to your
account; pick another one in Settings.

## i18n

All UI text lives in `lib/l10n/app_id.arb` (Indonesian, default) and
`lib/l10n/app_en.arb` (English).

- No hard-coded UI strings in widgets.
- Every key must exist in both ARB files; `flutter test` checks it.
- After editing an ARB run `flutter gen-l10n` (generated files in
  `lib/l10n/gen/` are committed).

## Specification

`specification/requirements.md` and `specification/invariants.md`
(OM-001 … OM-015) describe what the app does and the rules it must keep.

## License

[MIT](LICENSE)
