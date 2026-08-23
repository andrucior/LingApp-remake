# Chat Engine — Architecture & Implementation Plan

> **Status:** Planning. **Owner:** anyone touching the LLM feature.
> This document is the living design for the chat engine. **Update it whenever
> the architecture, provider model, manifest schema, or Rust FFI surface
> changes.** Do not let it drift from the code.

## 1. Goals & requirements

1. **Run local models** on-device (current `flutter_rust_bridge` + `llama.cpp`
   path) — the primary path.
2. **Switch to a remote API** (OpenAI-compatible, e.g. a self-hosted
   fine-tuned server or a hosted provider) with minimal friction — ideally
   only a config + registry change.
3. **Support the fine-tuning / MLOps workflow**: point the app at models you
   train and serve, and version them like artifacts.
4. **No dead code / no lock-in**: the UI (`ChatCubit`, `ChatScreen`) must not
   know whether a model is local or remote.
5. **Easy model switching at runtime** (a picker), with each model carrying
   metadata describing *how to run it*.

## 2. Current state — gaps to fix

| Area | Today | Problem |
|---|---|---|
| `ChatEngine` interface | `loadModel(path)` only | Assumes a *local file path*. Can't represent a remote model. |
| `ModelInfo` | url/sha256/sizeBytes/arch/contextLength | Local-file-centric; no notion of "provider type". |
| `ChatCubit.selectModel` | downloads → `_engine.loadModel(path)` | Tied to local download flow; can't branch to API. |
| DI (`injection.dart`) | `StubChatEngine` only | Real native engine not wired; no provider registry. |
| Native Rust | `generate()` implemented, applies the model's chat template (§4.1) | Remote path still Dart-only, as designed. |

## 3. Proposed architecture

Add a **provider** abstraction between the domain and the native/remote
engines, mirroring how `MusicRepository`/`VideoRepository` abstract their
backend.

```
domain/                       (pure Dart, no flutter, testable)
  ChatProvider        (abstract: the one thing the cubit talks to)
  ChatRequest, ChatParams (provider-agnostic generation inputs)
  ChatModelDescriptor  (generalized ModelInfo: local vs remote)
data/                         (implementations)
  LocalModelProvider   (wraps the FRB native engine + ModelRepository)
  RemoteChatProvider   (OpenAI-compatible HTTP streaming via Dio)
  provider_factory.dart       (builds a provider from a descriptor)
presentation/                 (unchanged contract)
  ChatCubit, ChatScreen
```

### 3.1 Domain — the contract everything uses

```dart
abstract class ChatProvider {
  Future<void> initialize();
  Future<void> loadModel(ChatModelDescriptor model,
      {void Function(double progress)? onProgress});
  Future<void> unloadModel();
  Stream<String> generate(ChatRequest request);
  void cancel();
}
```

- `generate` takes a **`ChatRequest`** (list of `LlmMessage` + `ChatParams`)
  instead of a bare prompt, so providers can apply their own chat
  templates/roles. This is the key enabler for remote APIs and for
  fine-tuned models that need specific templates.
- `loadModel` takes a **`ChatModelDescriptor`**, not a path. This is the key
  generalization.

### 3.2 `ChatModelDescriptor` (sealed local/remote types)

`ModelInfo` was replaced by a `sealed class ChatModelDescriptor` with two
concrete subtypes. Because the two kinds expose different data, the compiler
enforces that local-only fields are only reachable on a local model — no
nullable fields, no `!`. An exhaustive `switch` routes by concrete type.

```dart
enum ChatModelBackend { local, remote }

sealed class ChatModelDescriptor {
  final String id;            // stable identifier, e.g. "gemma-3-1b-it"
  final String name;
  final int contextLength;
  final String? chatTemplate; // shared optional field
  ChatModelBackend get backend;
  factory ChatModelDescriptor.fromJson(Map<String, dynamic> json); // picks subtype
}

class LocalChatModelDescriptor extends ChatModelDescriptor {
  final String fileUrl; // non-null: download source
  final String sha256;
  final int sizeBytes;
  String get fileName;
}

class RemoteChatModelDescriptor extends ChatModelDescriptor {
  final String remoteModelId;      // e.g. "my-ft-model-v3"
  final String? baseUrl;           // optional override
  final String? apiKeyEnv;         // key name, never the value
}
```

A single manifest (`model_manifest.json`) lists both kinds; each entry
self-describes how to run it. **This is the core of "easy switching"**: the
picker shows all entries, the factory switches on the concrete kind, and
routes accordingly.

### 3.3 Provider factory (the switchboard)

```dart
ChatProvider forModel(ChatModelDescriptor m) {
  if (m is LocalChatModelDescriptor) return localProvider;
  return remoteProvider ?? throw UnsupportedError('...');
}
```

- `LocalModelProvider` = current `ChatEngine` (FRB / llama.cpp) +
  `ModelRepository` download logic.
- `RemoteChatProvider` = streaming OpenAI-compatible client using the
  existing shared `Dio`.
- Adding a next backend later = one enum case + one provider + one factory
  branch; the cubit and UI never change.

### 3.4 `ChatCubit` changes (minimal)

- `selectModel(descriptor)` → `provider = factory.forModel(descriptor)`; if
  `local` and not downloaded, download; else set `baseUrl`/headers; then
  `loadModel`.
- Resolve the active `ChatProvider` from `state.selectedModel` on each send.
- `sendMessage` → build `ChatRequest` from the conversation + `ChatParams`;
  subscribe to `provider.generate(request)`.

## 4. Local native engine (Rust) — completing the loop

The generation loop in `api/generation.rs` is implemented:

1. Hold `MODEL_STORE` only to fetch the model, not across generation.
2. Build the prompt from the conversation, decode/sample/detokenize loop up
   to `max_tokens`, stopping on EOG.
3. Stream the generated string via an FRB stream sink.
4. Keep `backend.rs` (single lazy `LlamaBackend`), `sampler.rs`, `store.rs`;
   typed errors live in `error.rs`.

Rust stays purely local; remote handling lives entirely in Dart. Don't
overbuild the FFI — one `generate` + handle is enough.

### 4.1 Chat templating

`generate` takes `messages: Vec<ChatMessage>` (`{ role, content }`, mirrored
from Dart's `LlmMessage`), **not** a raw prompt string. Instruct models
(Gemma-3-*-it, Qwen2.5-*-Instruct, …) expect their turns wrapped in a
model-specific template (e.g. Gemma's `<start_of_turn>user\n...`); feeding
them unformatted, concatenated text makes them treat it as a document to
continue rather than a chat turn to respond to, so they'll often just echo
or continue the input instead of answering.

To avoid hardcoding one template per architecture, `generate` reads the
template baked into the loaded GGUF itself via `LlamaModel::chat_template`
and renders it with `LlamaModel::apply_chat_template(&template, &messages,
add_ass: true)` (from `llama_cpp_2`). This is generic across every
architecture in `model_manifest.json` as long as the GGUF embeds a
`tokenizer.chat_template` — true for all current manifest entries. A model
with no embedded template fails generation with `LlmError::
ChatTemplateUnavailable` rather than silently degrading to raw-text mode.
`ChatModelDescriptor.chatTemplate` in the manifest is reserved for
overriding this (e.g. `LlamaChatTemplate::new("chatml")` for a GGUF that
omits its template) but is not consumed by Rust yet — currently unset
manifest entries always use the model's own embedded template.

## 5. MLOps readiness

1. **Model = versioned artifact.** Your training pipeline (e.g.
   `unsloth`/`axolotl`) exports a GGUF (local) or a served endpoint
   (remote). Each becomes one `ChatModelDescriptor`. Add optional
   `version`/`tags` fields.
2. **Manifest driven.** `model_manifest.json` (or a fetched remote manifest)
   is the single source of truth; point the app at a different manifest URL
   to ship a new model family without a code release.
3. **Remote protocol = OpenAI-compatible chat completions (streaming).** This
   is the industry-standard interface; anything you serve (vLLM, llama.cpp
   server, TGI) or any hosted provider exposes it. Guarantees the "API
   shouldn't be a problem" requirement.
4. **Remote auth** via `baseUrl` + an API key from config/env (never
   hardcoded — per AGENTS.md security rules).
5. **Evaluation hook (optional, later):** log requests/responses to your
   backend for offline evals of fine-tuned models.

## 6. Implementation phases

### Phase 0 — Stable manifest & domain model (foundation)
- [x] Introduce `ChatModelBackend`; replace nullable `ModelInfo` with a
      `sealed` local/remote `ChatModelDescriptor`.
- [x] Generalize `ModelInfo` → `ChatModelDescriptor` (update `ModelRepository`,
      manifest parsing).
- [x] Introduce `ChatProvider`, `ChatRequest`, `ChatParams` in domain.
- [x] Tests: descriptor JSON round-trip; local-vs-remote discrimination.

### Phase 1 — Local path (unblocks existing UI)
- [x] Implement the Rust generation loop (`generate`), applying the model's
      chat template (§4.1); run `cargo fmt/clippy/test`.
- [x] Regenerate FRB bindings (`flutter_rust_bridge_codegen generate`).
- [x] Implement `LocalModelProvider` (adapts `ChatEngine` + download logic to
      the provider contract).
- [x] Implement `ProviderFactory`; wire the `local` branch.
- [x] Refactor `ChatCubit` to use `ChatProvider` via the factory; keep UI
      as-is.
- [ ] Widget/integration smoke test on device (load Gemma-3-1B, send message).

### Phase 2 — Remote path
- [ ] Implement `RemoteChatProvider` (streaming OpenAI-compatible via Dio;
      SSE parsing).
- [ ] Add a remote `ChatModelDescriptor` example to the manifest (or a
      dev-only override).
- [ ] Wire the `remote` branch in the factory.
- [ ] Integration test against a local llama.cpp server / mock SSE endpoint.

### Phase 3 — Polish & MLOps
- [ ] Runtime model picker shows a backend badge ("local"/"remote"/"f-t").
- [ ] Optional remote manifest fetch.
- [ ] Request/response logging endpoint for eval.
- [ ] Document the feature in `lib/features/llm/`.

## 7. Testing strategy
- **Unit:** `ChatModelDescriptor` parsing; `ProviderFactory` routing;
  `ChatRequest` building; `ChatCubit` state transitions (fake provider).
- **Rust:** `store` load/unload, sampler construction, generation with a tiny
  GGUF fixture (or mocked tokenizer).
- **Widget:** `ChatScreen` renders messages, picker, cancel — against a
  `FakeChatProvider`.
- **Integration:** local llama.cpp end-to-end on device; remote via a mock
  SSE server.
- Follow existing patterns: fakes over mocks, `#[cfg(test)]` in Rust,
  Arrange-Act-Assert in both, `checks` where assertions get complex.

## 8. Risks & mitigations
- **FRB streaming complexity** → start with a single `Future<String>
  generate`; add streaming only if UX requires. The cubit already streams
  chunks, so stitch native output into one emission.
- **Large tokenizer / KV memory on phone** → keep `contextLength` configurable,
  default small; choose <=1GB models (already done).
- **Remote SSE parsing** → isolate in `RemoteChatProvider`; unit-test with
  canned lines.
- **Manifest drift between local/remote fields** → validate `backend` in
  `fromJson`; tests cover both shapes.