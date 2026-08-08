use crate::engine::store;

pub fn load_model(path: String) -> Result<usize, String> {
    store::load(path)
}

pub fn unload_model(handle: usize) -> Result<(), String> {
    store::unload(handle)
}