/// Error types for the LLM engine.
#[derive(Debug, Clone)]
pub enum LlmError {
    /// Model not loaded or invalid path.
    ModelNotLoaded,
    /// Model load/parse error.
    ModelLoadFailed(String),
    /// Tokenization failed.
    TokenizationFailed,
    /// The model has no usable chat template, so a chat prompt can't be built.
    ChatTemplateUnavailable,
    /// Generation was cancelled.
    GenerationCancelled,
    /// Other runtime error.
    RuntimeError(String),
}

impl std::fmt::Display for LlmError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            LlmError::ModelNotLoaded => write!(f, "Model not loaded"),
            LlmError::ModelLoadFailed(msg) => write!(f, "Model load failed: {}", msg),
            LlmError::TokenizationFailed => write!(f, "Tokenization failed"),
            LlmError::ChatTemplateUnavailable => {
                write!(f, "Model has no chat template")
            }
            LlmError::GenerationCancelled => write!(f, "Generation cancelled"),
            LlmError::RuntimeError(msg) => write!(f, "Runtime error: {}", msg),
        }
    }
}

impl std::error::Error for LlmError {}
