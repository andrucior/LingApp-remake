use flutter_rust_bridge::frb;
use super::error::LlmError;
use crate::backend::BACKEND;
use llama_cpp_2::model::LlamaModel;
use std::sync::{Arc, Mutex};

/// Internal wrapper for the native model and metadata.
pub(crate) struct LoadedModel {
    pub(crate) inner: LlamaModel,
    pub(crate) name: String,
}

/// A handle to a loaded model (opaque to Dart).
#[derive(Clone)]
#[frb(opaque)]
pub struct Model {
    pub(crate) name: String,
}

impl Model {
    pub fn name(&self) -> String {
        self.name.clone()
    }
}

/// Thread-safe storage for the active model.
#[derive(Clone)]
#[frb(opaque)]
pub struct ModelStore {
    // We store the real model in an Arc<Mutex> so it can be shared with the generation thread.
    pub(crate) current: Arc<Mutex<Option<LoadedModel>>>,
}

impl ModelStore {
    pub fn new() -> Self {
        Self {
            current: Arc::new(Mutex::new(None)),
        }
    }

    /// Loads a GGUF model from a local file path.
    pub fn load_model(&self, path: &str) -> Result<(), LlmError> {
        let params = llama_cpp_2::model::params::LlamaModelParams::default();

        let model_inner = LlamaModel::load_from_file(&BACKEND, path, &params)
            .map_err(|e| LlmError::ModelLoadFailed(e.to_string()))?;

        let name = std::path::Path::new(path)
            .file_name()
            .and_then(|n| n.to_str())
            .unwrap_or("unknown")
            .to_string();

        let mut store = self.current.lock().unwrap();
        *store = Some(LoadedModel {
            inner: model_inner,
            name,
        });

        Ok(())
    }

    /// Unloads the current model.
    pub fn unload_model(&self) {
        let mut store = self.current.lock().unwrap();
        *store = None;
    }

    pub fn is_model_loaded(&self) -> bool {
        self.current.lock().unwrap().is_some()
    }

    /// Returns a lightweight handle to the loaded model.
    pub fn get_model(&self) -> Result<Model, LlmError> {
        let store = self.current.lock().unwrap();
        let loaded = store.as_ref().ok_or(LlmError::ModelNotLoaded)?;
        Ok(Model {
            name: loaded.name.clone(),
        })
    }
}

impl Default for ModelStore {
    fn default() -> Self {
        Self::new()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_model_store_lifecycle() {
        let store = ModelStore::new();
        assert!(!store.is_model_loaded());

        let model_res = store.get_model();
        assert!(matches!(model_res, Err(LlmError::ModelNotLoaded)));

        // Note: Real load_model requires a valid GGUF file which we don't have in tests yet,
        // but we can test the unload behavior.
        store.unload_model();
        assert!(!store.is_model_loaded());
    }
}
