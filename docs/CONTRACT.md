# Graphite Core API contract (v0.1)

Source of truth for how the Graphite Mail UI talks to its backend when it runs
**outside Tauri** (inside the QuietByte Office Mail tab). Extracted from
`quietbytehq/graphite-mail` v1.12.1, `src-tauri/src/lib.rs` (75 `#[tauri::command]`s).
Owner: Claude (project lead). Changes go through Claude, never edited ad hoc.

## Transport

- `graphite-core` = the existing Rust backend, run as a standalone local process.
- Listens on `127.0.0.1` only, port **47610** (overridable with `GRAPHITE_CORE_PORT`).
- Every request carries header `X-Graphite-Token: <token>`. The token is random per
  launch and written to `$XDG_RUNTIME_DIR/graphite-core/token` (mode 0600; on Windows
  `%LOCALAPPDATA%\graphite-core\token`). Requests without it get `401`.
  The UI served from `GET /` gets the token from `GET /token-bootstrap`, which answers only
  loopback requests whose `Origin` is graphite-core itself (Codex may propose a stronger scheme).
- **Commands:** `POST /cmd/<name>` with a JSON body of the named arguments, using the
  same camelCase names the UI already passes to `invoke()` (e.g. `{"folderId":"…","offset":0,"limit":50}`).
  - Success: `200` + JSON of the return value (`()` → `null`).
  - `CmdResult` error: `400` + `{"error":"<message>"}` (the same string Tauri returned).
- **Events:** `GET /events` is a Server-Sent Events stream. Each event:
  `event: <name>` + `data: <json payload>`.
- **Health:** `GET /health` → `{"ok":true,"version":"<x.y.z>"}` (no token; used by the
  OnlyOffice provider `check.url`).
- **UI files:** `GET /` serves the built Graphite web UI (`dist/`), so the Mail tab
  can just load `http://127.0.0.1:47610/`.

## Front-end shim

One module, `src/lib/bridge.ts`, exports `invoke()`, `listen()`, and dialog helpers.
It detects `window.__TAURI_INTERNALS__`: present → re-export Tauri's own functions
(standalone app unchanged); absent → use the HTTP/SSE transport above.
All 18 files importing `@tauri-apps/api/core`, the 2 using `@tauri-apps/api/event`,
the 1 using `@tauri-apps/api/window` and the 7 using `@tauri-apps/plugin-dialog`
switch their imports to `bridge.ts`. No other UI changes.

## Events (backend → UI)

| Event | Payload |
|---|---|
| `sync-finished` | `{ Ok?: SyncReport, Err?: string }` |
| `migration-progress` | `Progress` |
| `mailto` | `string` (mailto URL) |
| `link-failed` | `string` |

## Host-dependent commands (marked "host" below)

These take `tauri::AppHandle` today. In `graphite-core` they get a small `Host` trait
instead, with two implementations: Tauri (existing behaviour) and Headless:

- Opening a browser for OAuth (`sign_in`, `add_google_account`, `grant_contacts`,
  `enable_rules`): Headless opens the system browser with `xdg-open`/`start` and
  completes on the existing loopback redirect.
- Notifications (`set_notifications`, sync notifications): Headless uses
  `notify-rust` (D-Bus on Linux, toast on Windows).
- `open_attachment`: Headless saves to the temp folder and calls `xdg-open`/`start`
  (so OnlyOffice opens it). Later phase: QuietByte Office opens it as a sibling tab instead.
- `open_link`: system browser.
- `move_data_folder`: same logic, progress goes out as the `migration-progress` SSE event.
- `sync_now`: `sync-finished` goes out via SSE.

## File dialogs

`@tauri-apps/plugin-dialog` has no headless equivalent. Out of Tauri, `bridge.ts`
uses `<input type="file">` for "open" and the browser download for "save" in phase 1.
Paths that must be real disk paths (`import_contacts`, `export_vcards`,
`initialize_storage`, `save_attachment`, `move_data_folder`) get a new
`POST /dialog/open` / `POST /dialog/save` endpoint where `graphite-core` shows a
native dialog (`rfd` crate) and returns the chosen path.

## Commands

| Command | Arguments | Returns | | Host |
|---|---|---|---|---|
| `sign_in` | — | `CmdResult<Account>` | async | yes |
| `current_account` | — | `Option<Account>` |  |  |
| `sign_out` | — | `CmdResult<()>` |  |  |
| `list_accounts` | — | `Vec<Account>` |  |  |
| `remove_account` | `email: String` | `CmdResult<()>` |  |  |
| `add_google_account` | — | `CmdResult<Account>` | async | yes |
| `contacts_overview` | `query: String`, `account: Option<String>` | `CmdResult<contacts::Overview>` |  |  |
| `contact_detail` | `id: String` | `CmdResult<contacts::Detail>` |  |  |
| `refresh_contacts` | `account: Option<String>` | `CmdResult<Vec<contacts::AccountStatus>>` | async |  |
| `grant_contacts` | `email: String` | `CmdResult<Vec<contacts::AccountStatus>>` | async | yes |
| `remove_cached_contacts` | `email: String` | `CmdResult<()>` |  |  |
| `contact_details` | `ids: Vec<String>` | `CmdResult<Vec<contacts::Detail>>` |  |  |
| `set_contact_favourite` | `id: String`, `on: bool` | `CmdResult<()>` |  |  |
| `export_vcards` | `ids: Vec<String>`, `path: String` | `CmdResult<usize>` |  |  |
| `block_address` | `account: String`, `address: String` | `CmdResult<String>` | async |  |
| `import_contacts` | `account: String`, `path: String` | `CmdResult<local_contacts::ImportReport>` |  |  |
| `suggest_recipients` | `query: String`, `account: String` | `CmdResult<Vec<contacts::Suggestion>>` |  |  |
| `google_sign_in_available` | — | `bool` |  |  |
| `cancel_sign_in` | — | `()` |  |  |
| `add_imap_account` | `email: String`, `password: String`, `settings: Option<imap::ImapSettings>` | `CmdResult<Account>` | async |  |
| `admin_consent_link` | `email: Option<String>` | `String` |  |  |
| `check_session` | — | `CmdResult<bool>` | async |  |
| `setup_state` | — | `CmdResult<SetupState>` |  |  |
| `initialize_storage` | `path: String` | `CmdResult<()>` |  |  |
| `keyring_status` | — | `auth::KeyringStatus` |  |  |
| `sync_now` | — | `CmdResult<sync::SyncReport>` | async | yes |
| `get_notifications` | — | `bool` |  |  |
| `set_notifications` | `on: bool` | `CmdResult<()>` |  | yes |
| `list_folders` | — | `CmdResult<Vec<mail::Folder>>` |  |  |
| `list_messages` | `folder_id: String`, `offset: i64`, `limit: i64` | `CmdResult<Vec<mail::MessageRow>>` |  |  |
| `image_sender_allowed` | `address: String` | `CmdResult<bool>` |  |  |
| `set_image_sender` | `address: String`, `allowed: bool` | `CmdResult<()>` |  |  |
| `get_message` | `id: String` | `CmdResult<mail::MessageDetail>` | async |  |
| `search_messages` | `query: String` | `CmdResult<Vec<mail::MessageRow>>` |  |  |
| `set_read` | `id: String`, `read: bool` | `CmdResult<()>` |  |  |
| `set_flag` | `id: String`, `flagged: bool` | `CmdResult<()>` |  |  |
| `move_message` | `id: String`, `folder_id: String` | `CmdResult<()>` |  |  |
| `delete_message` | `id: String` | `CmdResult<()>` |  |  |
| `copy_message` | `id: String`, `folder_id: String` | `CmdResult<()>` |  |  |
| `mark_spam` | `id: String` | `CmdResult<()>` |  |  |
| `block_sender` | `id: String` | `CmdResult<String>` | async |  |
| `get_theme` | — | `String` |  |  |
| `set_theme` | `theme: String` | `CmdResult<()>` |  |  |
| `send_mail` | `draft: outbox::Draft` | `CmdResult<bool>` | async |  |
| `pending_actions` | — | `CmdResult<i64>` |  |  |
| `pending_details` | — | `CmdResult<Vec<outbox::QueueItem>>` |  |  |
| `retry_pending` | — | `CmdResult<()>` | async |  |
| `discard_failed` | — | `CmdResult<()>` |  |  |
| `data_folder_info` | — | `CmdResult<migrate::Info>` |  |  |
| `move_data_folder` | `target: String` | `CmdResult<String>` | async | yes |
| `list_attachments` | `message_id: String` | `CmdResult<Vec<attachments::AttachmentRow>>` | async |  |
| `open_attachment` | `id: String` | `CmdResult<()>` | async | yes |
| `save_attachment` | `id: String`, `dest: String` | `CmdResult<String>` | async |  |
| `save_draft` | `draft: drafts::DraftRow` | `CmdResult<String>` |  |  |
| `list_drafts` | — | `CmdResult<Vec<drafts::DraftRow>>` |  |  |
| `delete_draft` | `id: String` | `CmdResult<()>` |  |  |
| `get_signature` | `email: String` | `String` |  |  |
| `set_signature` | `email: String`, `text: String` | `CmdResult<()>` |  |  |
| `list_rules` | — | `CmdResult<Vec<rules::RuleView>>` |  |  |
| `save_rule` | `rule: rules::Rule` | `CmdResult<()>` | async |  |
| `delete_rule` | `id: String` | `CmdResult<()>` | async |  |
| `set_rule_enabled` | `id: String`, `on: bool` | `CmdResult<()>` | async |  |
| `run_rule` | `id: String`, `folder_id: String` | `CmdResult<usize>` | async |  |
| `enable_rules` | `email: String` | `CmdResult<Account>` | async | yes |
| `list_calendars` | — | `CmdResult<Vec<calendar::Calendar>>` |  |  |
| `list_events` | `start: i64`, `end: i64` | `CmdResult<Vec<calendar::Event>>` |  |  |
| `rsvp_event` | `id: String`, `response: String` | `CmdResult<()>` | async |  |
| `create_event` | `event: calendar::NewEvent` | `CmdResult<String>` | async |  |
| `delete_event` | `id: String` | `CmdResult<()>` | async |  |
| `open_link` | `url: String` | `CmdResult<()>` |  | yes |
| `app_ready` | — | `()` |  |  |
| `log_js` | `message: String` | `()` |  |  |
| `create_folder` | `name: String`, `parent_id: Option<String>`, `account: Option<String>` | `CmdResult<String>` | async |  |
| `rename_folder` | `id: String`, `name: String` | `CmdResult<()>` | async |  |
| `delete_folder` | `id: String` | `CmdResult<()>` | async |  |
## Changes in v0.2 (2026-12-19, after review of graphite-mail draft PR #26)

- `mailto` event payload is the **bare address** the Tauri app emits today (not a full mailto URL).
- `sync_now`: the result comes back as the command response; the headless host **also** emits
  `sync-finished` on SSE (Tauri UI keeps its current behaviour).
- **Auth for SSE:** browsers cannot set headers on `EventSource`, so `GET /token-bootstrap` sets the token
  as an `HttpOnly; SameSite=Strict; Path=/` cookie (`graphite_token`) and the server accepts **either** the
  `X-Graphite-Token` header **or** that cookie on every endpoint, including `/events`. Never accept the
  token as a URL query parameter (it would leak into logs and history).
- `/token-bootstrap` answers only requests from 127.0.0.1 whose `Host` is `127.0.0.1:<port>` (DNS-rebinding
  guard) and whose `Origin`, if present, is the server itself.
- Attachments in Compose need real disk paths: use `POST /dialog/open` (native `rfd` dialog in graphite-core);
  the `<input type=file>` fallback is not enough for attachments.
- Windows opening uses `ShellExecute` via the `open` crate (accepted).
- Note for later (not blocking): graphite-core currently links Tauri through `host.rs`; feature-gating that
  out of the headless binary can come in a later step.
