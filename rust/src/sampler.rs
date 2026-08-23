use crate::api::generation::GenerationParams;
use llama_cpp_2::sampling::LlamaSampler;

/// Builds a sampler chain based on generation parameters.
pub(crate) fn build_sampler(params: &GenerationParams) -> LlamaSampler {
    // Note: seed 1234 for consistency in benchmarks; could be randomized.
    LlamaSampler::chain_simple([
        LlamaSampler::top_p(params.top_p, 1),
        LlamaSampler::temp(params.temperature),
        LlamaSampler::dist(1234),
    ])
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_build_sampler_success() {
        let params = GenerationParams {
            temperature: 0.7,
            top_p: 0.9,
            max_tokens: 10,
            context_size: 512,
        };
        let _sampler = build_sampler(&params);
        // If it doesn't panic, it's successful for this unit test level
    }
}
