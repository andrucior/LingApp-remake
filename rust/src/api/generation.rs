use super::error::LlmError;
use super::store::ModelStore;
use crate::backend::BACKEND;
use crate::frb_generated::StreamSink;
use crate::sampler::build_sampler;
use encoding_rs::UTF_8;
use flutter_rust_bridge::frb;
use llama_cpp_2::context::params::LlamaContextParams;
use llama_cpp_2::llama_batch::LlamaBatch;
use llama_cpp_2::model::{AddBos, LlamaChatMessage};
use std::num::NonZeroU32;

/// Generation parameters.
#[derive(Debug, Clone)]
pub struct GenerationParams {
    pub temperature: f32,
    pub top_p: f32,
    pub max_tokens: i32,
    pub context_size: i32,
}

/// One chat turn, mirrored to Dart's `LlmMessage`. `role` is `"system"`,
/// `"user"`, or `"assistant"`, matching the model's chat template.
#[derive(Debug, Clone)]
pub struct ChatMessage {
    pub role: String,
    pub content: String,
}

#[derive(Clone)]
#[frb(opaque)]
pub struct MockLlmEngine {
    pub model_store: ModelStore,
}

impl MockLlmEngine {
    pub fn new(model_store: ModelStore) -> Self {
        Self { model_store }
    }

    /// Generates text as a stream of tokens (as strings).
    ///
    /// The generation runs in a dedicated thread to avoid blocking the FFI pool.
    pub fn generate(
        &self,
        messages: Vec<ChatMessage>,
        params: GenerationParams,
        sink: StreamSink<String>,
    ) -> Result<(), LlmError> {
        let store_clone = self.model_store.current.clone();

        std::thread::spawn(move || {
            let res = (|| -> Result<(), LlmError> {
                let store = store_clone.lock().unwrap();
                let loaded = store.as_ref().ok_or(LlmError::ModelNotLoaded)?;

                let ctx_params = LlamaContextParams::default()
                    .with_n_ctx(NonZeroU32::new(params.context_size as u32));

                let mut ctx = loaded
                    .inner
                    .new_context(&BACKEND, ctx_params)
                    .map_err(|e| {
                        LlmError::RuntimeError(format!("Failed to create context: {}", e))
                    })?;

                // Render via the GGUF's own template — an instruct model given
                // unmarked text tends to just echo/continue it instead of replying.
                let template = loaded
                    .inner
                    .chat_template(None)
                    .map_err(|_| LlmError::ChatTemplateUnavailable)?;

                let chat_messages = messages
                    .iter()
                    .filter(|m| !m.content.is_empty())
                    .map(|m| LlamaChatMessage::new(m.role.clone(), m.content.clone()))
                    .collect::<Result<Vec<_>, _>>()
                    .map_err(|e| LlmError::RuntimeError(format!("Invalid chat message: {}", e)))?;

                let prompt = loaded
                    .inner
                    .apply_chat_template(&template, &chat_messages, true)
                    .map_err(|e| {
                        LlmError::RuntimeError(format!("Failed to apply chat template: {}", e))
                    })?;

                let tokens = loaded
                    .inner
                    .str_to_token(&prompt, AddBos::Always)
                    .map_err(|_| LlmError::TokenizationFailed)?;

                let mut batch = LlamaBatch::new(tokens.len().max(1), 1);
                for (i, token) in tokens.iter().enumerate() {
                    batch.add(*token, i as i32, &[0], i == tokens.len() - 1);
                }

                ctx.decode(&mut batch)
                    .map_err(|e| LlmError::RuntimeError(format!("Initial decode failed: {}", e)))?;

                let mut sampler = build_sampler(&params);
                let mut n_cur = tokens.len() as i32;
                let mut decoder = UTF_8.new_decoder();

                for _ in 0..params.max_tokens {
                    let token_id = sampler.sample(&ctx, batch.n_tokens() - 1);
                    sampler.accept(token_id);

                    if loaded.inner.is_eog_token(token_id) {
                        break;
                    }

                    let token_str = loaded
                        .inner
                        .token_to_piece(token_id, &mut decoder, true, None)
                        .map_err(|e| {
                            LlmError::RuntimeError(format!("Detokenization failed: {}", e))
                        })?;

                    if sink.add(token_str).is_err() {
                        // User cancelled the stream
                        return Ok(());
                    }

                    batch.clear();
                    batch.add(token_id, n_cur, &[0], true);
                    ctx.decode(&mut batch)
                        .map_err(|e| LlmError::RuntimeError(format!("Decode failed: {}", e)))?;

                    n_cur += 1;
                }

                Ok(())
            })();

            if let Err(e) = res {
                let _ = sink.add(format!("\n[Error: {}]", e));
            }
            // Sink is dropped here, closing the stream.
        });

        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::time::Instant;

    #[test]
    fn test_benchmark_sampler_build() {
        let params = GenerationParams {
            temperature: 0.7,
            top_p: 0.9,
            max_tokens: 10,
            context_size: 512,
        };
        let start = Instant::now();
        let _sampler = build_sampler(&params);
        let duration = start.elapsed();
        println!("Sampler build took: {:?}", duration);
    }
}
