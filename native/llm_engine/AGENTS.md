# AI rules for the LLM engine crate (Rust)

You are an expert Rust developer. This crate is the native local LLM engine
embedded in the parent Flutter app. It is a `flutter_rust_bridge` (FRB)
bridge around `llama.cpp`. These rules apply alongside the root `AGENTS.md`
embedded in the parent Flutter app. It is a `flutter_rust_bridge` (FRB)
bridge around `llama.cpp`. These rules apply alongside the root `AGENTS.md`
(Flutter rules). This file augments, never replaces, that file.

## Keep the design doc in sync

The overall chat engine architecture — provider abstraction,
`ChatModelDescriptor` (local vs remote switching), MLOps plan — is defined in
`lib/features/llm/CHAT_ENGINE_ARCHITECTURE.md`. Whenever you change this
crate's public FFI surface, the model loading/generation flow, or the model
manifest schema, **update that document** in the same change. It MUST reflect
the code, never drift from it.

## Crate overview

- Crate type is `crate-type = ["cdylib", "staticlib", "rlib"]`; the public
  surface is the `api` module, mirrored to Dart by `flutter_rust_bridge`.
- Layout:
  - `api/` — only public FRB-exported functions and types. Keep it thin; no
    real logic here.
  - `engine/` — internals: `backend`, `store`, `sampler`.
  - `error.rs` — crate-level error type. Use it instead of `String` errors.
- Generated bound (`frb_generated.rs`, Dart under `lib/rust/`) must NEVER be
  hand-edited. After changing `api/`, regenerate with
  `flutter_rust_bridge_codegen generate`.

## Flutter <-> Rust bridge specifics

- Keep exported types returnable across FFI: prefer `usize` handles, records,
  and plain serializable structs. Never return raw pointers.
- A loaded model is referenced by an opaque `usize` handle that indexes the
  process-wide `MODEL_STORE`. Handles are the only thing that crosses the FFI
  boundary; `LlamaModel` never leaves the crate.
- Every new public `api/` function MUST be accompanied by a mirroring Dart
  binding; regenerate the bridge afterward and re-run the Flutter app's
  `dart format lib test && flutter analyze`.
- Thread-safety: this is a polling generate API. Avoid holding the
  `MODEL_STORE` mutex across the whole generation loop.

## Core principles

- All code MUST be fully optimized: minimize algorithmic big-O for memory and
  runtime, use parallelization/`SIMD` where appropriate, and follow DRY. No
  code beyond what is needed to solve the stated problem; no technical debt.
- Prefer the right small, low-overhead crate over hand-rolling optimized
  code (e.g. `thiserror`, `serde`/`serde_json`).
- Review your own output for a further optimization pass before handing off.

## Style and formatting

- `rustfmt` defaults: 4-space indent (never tabs), 100-char line limit.
- Naming: `snake_case` for functions/variables/modules, `PascalCase` for
  types/traits, `SCREAMING_SNAKE_CASE` for constants.
- Follow the Rust API Guidelines and idiomatic Rust conventions.
- NO emoji or emoji-like unicode (✓, ✗), except in tests that exercise
  multibyte input.
- Meaningful, descriptive names; single-responsibility functions kept under
  5 parameters (use a config struct otherwise). Return early to reduce
  nesting; prefer iterators/adapters over manual loops.
- Avoid tautological comments (restating what one glance and the name already
  show). Never leak originating prompts into comments.

## Type system

- Leverage the type system to prevent bugs at compile time.
- NO `.unwrap()` in library or production code.
  `.       expect("...")` only for invariant violations.
- Prefer `Result<T, E>` for fallible operations; propagate with `?`.
- Use meaningful custom error types with `thiserror`; use `anyhow` for
  application-level error context `.context()`.
- Use newtypes to distinguish semantically different values; prefer
  `Option<T>` over sentinel values.

## Errors

- Define and use the crate `Error` from thiserror (see `error.rs`); do not
  bubble `String`/`.to_string()` errors out of `api/` without a typed error.

## Struct and enum design

- Focus types on a single responsibility.
- Derive `Debug`, `Clone`, `PartialEq` where appropriate; `Default` when a
  sensible default exists. Prefer composition. Keep fields private; provide
  accessors or builder patterns when needed.

## Testing

- Pure domain/engine logic: built-in `#[test]` + `cargo test`, Arrange-Act-Assert,
  in `#[cfg(test)]` modules. Import helper mocks with `use super::*`.
- Do not commit commented-out tests.
- Avoid tests that spin up the full llama.cpp backend unless necessary.

## Imports and dependencies

- Order imports: standard library, external crates, local modules (rustfmt
  handles this).
- No wildcard imports except test modules (`use super::*`) and genuine
  preludes.
- Document dependency choices in `Cargo.toml` with sensible version
  constraints. In particular: `flutter_rust_bridge`, `llama-cpp-2`, `serde`,
  `serde_json`, `thiserror`, `once_cell`.

## Rust best practices

- Never `unsafe` unless necessary; when used, document the safety invariants.
- Call `.clone()` explicitly; avoid hidden clones in closures/iterators.
- Exhaustive `match`; avoid catch-all `_` where possible. Prefer `if let` /
  `while let` for single patterns. Use `enumerate()` over manual counters.
- Use `format!` for string formatting; prefer `&str` over `String` when
  appropriate; use `Cow<'_, str>` for conditionally-owned data; allocate with
  `Vec::with_capacity` when the size is known.

## Memory and performance

- Avoid unnecessary allocations; prefer stack allocation; use `Arc`/`Rc`
  (i.e. `Arc<Mutex<_>>` in the model store) judiciously, prefer borrowing.
- Never run benchmarks in parallel; never use `target-cpu=native`/`RUSTFLAGS`
  for them; make benchmarks fair, independent, and apples-to-apples.

## Concurrency

- Use `Send`/`Sync` bounds purposefully; `rayon` for CPU-bound
  parallelization; prefer `RwLock` over `Mutex` where shared reads dominate;
  use channels for message passing.
- Async runtime is `tokio` only if async work is added; this crate is
  currently synchronous/polling.

## Security

- Never store secrets in code; use env vars via `dotenvy`/`std::env` and keep
  `.env` in `.gitignore`. Never log passwords, tokens, or PII. Prefer `secrecy`
  for sensitive types.

## Tooling and CI checks (run in the crate root)

- `cargo fmt --check`
- `cargo clippy -- -D warnings`
- `cargo build` with no warnings (warnings via `-D warnings` in CI, not
  `#![deny(warnings)]`)
- `cargo test` (all pass)
- `cargo doc` for docs
- After FRB/`api/` changes: `flutter_rust_bridge_codegen generate`
- NEVER read `Cargo.lock` unless strictly necessary. Do not build a Python or
  WASM package from this crate (a Pure Flutter/Dart interop only).

## Commit hygiene

- Clear, descriptive commit messages.
- No commented-out code, `dbg!`/`println!` debug statements, or credentials.
- All public items have doc comments; keep docs in sync with code.