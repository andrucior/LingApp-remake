use super::generation::{MockLlmEngine, GenerationParams};
use super::store::ModelStore;
use crate::frb_generated::StreamSink;
use std::sync::{Arc, Mutex, OnceLock};

#[flutter_rust_bridge::frb(sync)]
pub fn greet(name: String) -> String {
    format!("Hello, {name}!")
}

#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}

/// Global LLM engine instance (lazy-initialized).
fn llm_engine() -> &'static Arc<Mutex<Option<MockLlmEngine>>> {
    static ENGINE: OnceLock<Arc<Mutex<Option<MockLlmEngine>>>> = OnceLock::new();
    ENGINE.get_or_init(|| Arc::new(Mutex::new(None)))
}

/// Initializes the LLM engine.
#[flutter_rust_bridge::frb(sync)]
pub fn initialize_engine() {
    let engine = MockLlmEngine::new(ModelStore::new());
    let mut state = llm_engine().lock().unwrap();
    *state = Some(engine);
}

/// Loads a model from a file path.
#[flutter_rust_bridge::frb(sync)]
pub fn load_model(path: String) {
    let engine_lock = llm_engine().lock().unwrap();
    if let Some(engine) = engine_lock.as_ref() {
        let _ = engine.model_store.load_model(&path);
    }
}

/// Unloads the currently loaded model.
#[flutter_rust_bridge::frb(sync)]
pub fn unload_model() {
    let engine_lock = llm_engine().lock().unwrap();
    if let Some(engine) = engine_lock.as_ref() {
        engine.model_store.unload_model();
    }
}

/// Generates text from a prompt as a stream of string chunks.
///
/// The stream produces tokens (as strings) one at a time until generation
/// completes or the stream is cancelled.
#[flutter_rust_bridge::frb(stream_dart_await)]
pub async fn generate(
    prompt: String,
    temperature: f32,
    top_p: f32,
    max_tokens: i32,
    context_size: i32,
    sink: StreamSink<String>,
) {
    let engine_lock = llm_engine().lock().unwrap();
    if let Some(engine) = engine_lock.as_ref() {
        let params = GenerationParams {
            temperature,
            top_p,
            max_tokens,
            context_size,
        };
        let _ = engine.generate(prompt, params, sink);
    }
}
