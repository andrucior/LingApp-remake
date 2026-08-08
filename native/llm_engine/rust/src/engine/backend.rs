use llama_cpp_2::llama_backend::LlamaBackend;
use once_cell::sync::Lazy;
use std::sync::atomic::AtomicUsize;

pub static BACKEND: Lazy<LlamaBackend> =
    Lazy::new(|| LlamaBackend::init().expect("llama.cpp backend init failed"));

pub static NEXT_HANDLE: AtomicUsize = AtomicUsize::new(1);
