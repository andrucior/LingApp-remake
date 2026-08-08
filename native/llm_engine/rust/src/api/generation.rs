use crate::engine::{sampler, store::MODEL_STORE};
use std::num::NonZeroU32;

#[derive(Debug, Clone)]
pub struct GenParams {
    pub temperature: f32,
    pub top_p: f32,
    pub max_tokens: u32,
    pub context_size: u32,
}

pub fn generate(handle: usize, prompt: String, params: GenParams) -> Result<String, String> {
    let store = MODEL_STORE.lock().unwrap();
    let loaded = store.get(&handle).ok_or("nieprawidłowy handle modelu".to_string())?; // ⚠️ patrz uwaga

    let ctx_params = llama_cpp_2::context::params::LlamaContextParams::default()
        .with_n_ctx(NonZeroU32::new(params.context_size));

    let mut ctx = loaded
        .model
        .new_context(&crate::engine::backend::BACKEND, ctx_params)
        .map_err(|e| e.to_string())?;

    let tokens = loaded
        .model
        .str_to_token(&prompt, llama_cpp_2::model::AddBos::Always)
        .map_err(|e| e.to_string())?;

    let mut sampler = sampler::build_sampler(&params);

    // TODO: właściwa pętla decode + sample + detokenize, do params.max_tokens
    todo!("pętla generująca — dokończymy w kolejnym kroku")
}