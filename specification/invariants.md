# Invariants: Orqestra Mobile

Status: **Confirmed.**

| ID | Rule | How to check |
|---|---|---|
| OM-001 | The phone never starts an agent process; every agent turn runs on a desktop device. | code review: no process spawn; relay integration test |
| OM-002 | One permission request gets exactly one final answer. A second answer (from phone or desktop) is refused and its sender sees the answer that won. | server test: two concurrent answers; desktop test |
| OM-003 | A phone answer for a request that expired, was cancelled, or belongs to another turn/generation has no effect on the agent. | desktop test with a different generation and a cancelled context |
| OM-004 | A permission answer from the phone is only "allow once" or "deny"; the phone cannot add permanent rules. | server test rejects other payloads; UI review |
| OM-005 | Every permission answer and message from the phone is recorded with source `mobile` and the device ID; the source is never rewritten to `desktop`/local owner. | unit test on event storage |
| OM-006 | Only agent tool-permission approvals reach the phone; no other approval type has a path from the phone or the relay endpoints. | review callers of the approval function; endpoint test |
| OM-007 | A message from the phone runs at most once, on one device, for the target chat. | server test: two devices claim the queue concurrently |
| OM-008 | Quick captures and inbox changes made offline are sent exactly once (ID created on the phone, idempotent on the server). | test resending the same ID |
| OM-009 | The phone only changes records it created itself or the `read`/`resolved` fields of inbox items; other records are read-only. | server test + review of the phone's store |
| OM-010 | The device token is kept in secure storage (Keychain/Keystore), never in shared_preferences, logs, or crash reports. | code review; check Talker logs |
| OM-011 | A revoked token or refused access (401/403) signs the session out and deletes the local cache. | widget/integration test with a fake server |
| OM-012 | An unknown record kind or an unparseable body is ignored without a crash and without deleting other data. | parser unit test |
| OM-013 | A new-chat request runs at most once, only on the target device, and only in a project folder registered on that device; a path from the phone is never used raw. | desktop test: unknown project, path traversal, double claim |
| OM-014 | Every UI string comes from ARB; every key exists in both `app_id.arb` and `app_en.arb`. | test comparing both ARBs' keys; lint for string literals in widgets |
| OM-015 | The build you install is a release build; no debug feature or endpoint is active in release. | build configuration review; `kReleaseMode` guards |

## No default host

The app has no built-in server. It makes no network request (sync or
connectivity check) until the user has entered a server URL. Only `https://`
URLs are accepted; plain `http://` works only for localhost / private LAN
addresses in debug builds. The URL is not secret and is stored in
shared_preferences next to the session; the token stays in secure storage
(OM-010). Check: `test/server_url_test.dart` (no URL → zero requests; URL
validation).
