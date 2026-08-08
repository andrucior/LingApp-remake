use crate::api::generation::GenParams;
use llama_cpp_2::sampling::LlamaSampler;

pub(crate) fn build_sampler(params: &GenParams) -> LlamaSampler {
    LlamaSampler::chain_simple([
        LlamaSampler::top_p(params.top_p, 1),
        LlamaSampler::temp(params.temperature),
        LlamaSampler::dist(1234),
    ])
}