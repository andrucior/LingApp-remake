use crate::engine::backend::{BACKEND, NEXT_HANDLE};
use llama_cpp_2::model::LlamaModel;
use once_cell::sync::Lazy;
use std::collections::HashMap;
use std::sync::atomic::Ordering;
use std::sync::Mutex;

pub(crate) struct LoadedModel {
    pub(crate) model: LlamaModel,
}

pub(crate) static MODEL_STORE: Lazy<Mutex<HashMap<usize, LoadedModel>>> =
    Lazy::new(|| Mutex::new(HashMap::new()));

pub(crate) fn load(path: String) -> Result<usize, String> {
    let model_params = llama_cpp_2::model::params::LlamaModelParams::default(); // ⚠️ patrz uwaga niżej
    let model = LlamaModel::load_from_file(&BACKEND, &path, &model_params) // ⚠️ literówka LLamaModel -> LlamaModel
        .map_err(|e| e.to_string())?;

    let handle = NEXT_HANDLE.fetch_add(1, Ordering::Relaxed);
    MODEL_STORE.lock().unwrap().insert(handle, LoadedModel { model });
    Ok(handle)
}

pub(crate) fn unload(handle: usize) -> Result<(), String> {
    MODEL_STORE.lock().unwrap().remove(&handle);
    Ok(())
}