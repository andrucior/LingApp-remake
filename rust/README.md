# LLM Engine Native Crate

This crate is the local native LLM engine used by the Flutter app. It is a
`flutter_rust_bridge` (FRB) wrapper around `llama.cpp` via `llama-cpp-2`.

It provides the **local** model backend only. Remote/API chat is handled in
Dart.

## Architecture

The overall chat engine architecture (provider abstraction,
`ChatModelDescriptor`, local vs remote switching) lives in
`lib/features/llm/CHAT_ENGINE_ARCHITECTURE.md`.

## Structure

- `src/api/` — Public FFI surface (mirrored to Dart).
- `src/backend.rs` — Lazy-initialized `LlamaBackend` singleton.
- `src/sampler.rs` — Sampler chain construction.
- `src/api/store.rs` — Thread-safe model storage.
- `src/api/generation.rs` — Tokenization and the main inference loop.

## Development

After changing files in `src/api/`, regenerate Dart bindings:
```bash
flutter_rust_bridge_codegen generate
```
