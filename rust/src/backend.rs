use llama_cpp_2::llama_backend::LlamaBackend;
use once_cell::sync::Lazy;

/// Global llama.cpp backend singleton.
/// Initialized once on first use.
pub static BACKEND: Lazy<LlamaBackend> = Lazy::new(|| {
    LlamaBackend::init().expect("Failed to initialize llama.cpp backend")
});
