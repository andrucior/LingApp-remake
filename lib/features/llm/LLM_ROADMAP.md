# Roadmap: Refactor & Phase 2 Features

This document outlines the planned improvements and upcoming features for the local LLM integration.

## 1. Rust Engine Hygiene (Refactor)
- **Error Handling:** Replace remaining `.unwrap()` calls in `generation.rs` and `store.rs` with `anyhow` context or explicit error mapping.
- **Context Management:** Implement KV cache shifting/management so the chat doesn't fail when the conversation exceeds `context_size`.
- **Thread Safety:** Review `MODEL_STORE` mutex usage to ensure zero-overhead sharing between generation threads.

## 2. Smart Prompt Templating (Refactor)
- Currently, `LocalModelProvider` simple joins messages with `\n`, which confuses models like Gemma or Llama.
- **Goal:** Implement support for Chat Templates (e.g., Jinja-like or hardcoded for specific architectures).
- **Action:** Move formatting logic to a dedicated `ChatTemplate` class in Dart.

## 3. Remote Path Integration (Phase 2 Feature)
- **Goal:** Implement `RemoteChatProvider` to allow switching to OpenAI-compatible APIs with the same UI.
- **Action:** 
    - Create `OpenAiChatProvider` using the project's existing `Dio` instance.
    - Implement SSE (Server-Sent Events) streaming parser in Dart.
    - Wire it into `ProviderFactory`.

## 4. UI/UX Enhancements
- **Markdown Rendering:** Use `flutter_markdown` to render assistant responses (handling code blocks, bold text, etc.).
- **Auto-scroll:** Ensure the chat window automatically follows the latest generated token during streaming.
- **Stop Button:** Implement explicit interruption of the native generation thread from the UI.
