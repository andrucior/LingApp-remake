# LLM Engine Native Crate

This crate is the local native LLM engine used by the Flutter app. It is a
`flutter_rust_bridge` (FRB) wrapper around `llama.cpp` via `llama-cpp-2`.

It provides the **local** model backend only. Remote/API chat is handled in
Dart (see the architecture doc below). Keep this crate's FFI surface thin:
one `generate` + an opaque `usize` handle is enough.

> **Design:** The overall chat engine architecture (provider abstraction,
> `ChatModelDescriptor`, local vs remote switching, MLOps plan) lives in
> `lib/features/llm/CHAT_ENGINE_ARCHITECTURE.md`. Read it before changing
> this crate's public API. Update it whenever this crate's FFI surface or the
> model loading flow changes.

## Current status

- A `flutter_rust_bridge` scaffold around `llama.cpp`:
  - `api/model.rs` — `load_model` / `unload_model` via an opaque handle.
  - `api/generation.rs` — `GenParams` + `generate` (**generation loop is a
    `todo!()` stub**).
  - `engine/` — lazy `backend`, `MODEL_STORE`, sampler construction.
  - `error.rs` — crate error type (currently empty).
- See `AGENTS.md` in this crate for coding standards (they apply alongside
  the repo root `AGENTS.md`).

## Next steps

1. Install Rust and the Android/iOS toolchains.
2. Finish the generation loop in `api/generation.rs` (tokenize → sample →
   detokenize up to `max_tokens`, stop on EOS).
3. Add typed errors in `error.rs`.
4. Regenerate Dart bindings with `flutter_rust_bridge_codegen`.
5. Implement the Dart `LocalModelProvider` that wraps these bindings.
6. Integrate the compiled native library into the Flutter Android and iOS
   projects.
