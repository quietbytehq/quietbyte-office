# Brief: Phase 2, graphite-core service (Codex)

Repository: `quietbytehq/graphite-mail` (Tauri 2 + React 19 + TypeScript, Rust backend in
`src-tauri/`, Apache 2.0). Work on a new branch **`core-service`** and open a pull request.
Do not touch `main` directly.

## Context

Graphite Mail is going to run as a tab inside a desktop office suite whose tabs are
embedded Chromium, where Tauri is not available. The UI therefore needs to reach the
existing Rust backend over local HTTP instead of Tauri IPC. The full interface is in
`CONTRACT.md` (pasted below). Follow it exactly; if something in it is wrong or
impossible, say so in the PR description instead of changing the interface yourself.

## Tasks

1. **Refactor, don't rewrite.** Move command logic out of the `#[tauri::command]` wrappers
   in `src-tauri/src/lib.rs` into plain functions, so Tauri and the new service call the
   same code. Introduce a `Host` trait for the 9 commands that take `tauri::AppHandle`
   (see CONTRACT.md) with a Tauri implementation and a headless one.
2. **New binary `graphite-core`** (in the same Cargo workspace): an `axum` server on
   `127.0.0.1:47610` exposing `POST /cmd/<name>` for all 75 commands, `GET /events` (SSE)
   for the 4 events, `GET /health`, `/dialog/open` + `/dialog/save` (`rfd`), and static
   serving of the built UI from `dist/`. Token auth exactly as in CONTRACT.md.
3. **Front-end shim `src/lib/bridge.ts`**: `invoke`, `listen`, dialog helpers; uses Tauri
   when `window.__TAURI_INTERNALS__` exists, otherwise HTTP/SSE. Switch every import of
   `@tauri-apps/api/*` and `@tauri-apps/plugin-dialog` in `src/` to it. Read the token from
   a `GET /token-bootstrap` that only answers when the request comes from loopback and the
   page itself was served by graphite-core (or propose a better local-only scheme in the PR).
4. **Tests:** keep all existing `vitest` and Rust tests passing; add tests for the shim
   (both modes) and for at least the auth, error format and SSE parts of the server.

## Acceptance

- `npm run tauri dev` still works exactly as before (standalone app unchanged).
- `cargo run --bin graphite-core` + opening `http://127.0.0.1:47610/` in Chrome gives a
  working Graphite: sign in, read and send mail, calendar, attachments.
- The server never binds to anything except 127.0.0.1, and rejects requests without the token.
- PR description lists anything in CONTRACT.md you couldn't follow and why.

## Don'ts

- Don't change the UI's look or behaviour beyond the import switch.
- Don't add telemetry, external services or new network endpoints beyond the contract.
- Don't bump unrelated dependencies.
