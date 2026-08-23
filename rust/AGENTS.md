# AI rules for the LLM engine crate (Rust)

You are an expert Rust developer. This crate is the native local LLM engine
embedded in the parent Flutter app. It is a `flutter_rust_bridge` (FRB)
bridge around `llama.cpp`. These rules apply alongside the root `AGENTS.md`
embedded in the parent Flutter app. This file augments, never replaces, that file.

## Keep the design doc in sync

The overall chat engine architecture — provider abstraction,
`ChatModelDescriptor` (local vs remote switching), MLOps plan — is defined in
`lib/features/llm/CHAT_ENGINE_ARCHITECTURE.md`. Whenever you change this
crate's public FFI surface, the model loading/generation flow, or the model
manifest schema, **update that document** in the same change. It MUST reflect
the code, never drift from it.

## Crate overview

- Crate type is `crate-type = ["cdylib", "staticlib"]`; the public
  surface is the `api` module, mirrored to Dart by `flutter_rust_bridge`.
- Layout:
  - `src/api/` — only public FRB-exported functions and types. Keep it thin.
  - `src/backend.rs`, `src/sampler.rs`, `src/api/store.rs` — engine internals.
  - `src/api/error.rs` — crate-level error type. Use it instead of `String` errors.

## Rust <-> Flutter specifics

- Keep exported types returnable across FFI: prefer `usize` handles, records,
  and plain serializable structs.
- Thread-safety: Generation happens in a dedicated thread to avoid blocking
  the FFI worker pool. Use `StreamSink<String>` for token-by-token updates.

## Core principles

- All code MUST be fully optimized: minimize algorithmic big-O for memory and
  runtime.
- Use `thiserror` for typed errors and `anyhow` for context.
- NO `.unwrap()` in production code.

## Style and formatting

- `rustfmt` defaults: 4-space indent, 100-char line limit.
- Follow Rust API Guidelines.
- Comments: prefer self-explanatory code over comments. Add one only for
  non-obvious rationale (a hidden constraint, a workaround, a subtle
  invariant), never to restate what the code does. Keep it to one line where
  possible; avoid multi-paragraph comment blocks.
