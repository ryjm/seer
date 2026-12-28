pub(super) fn weights() -> Vec<u8> {
    let path = std::env::var("RWKV_WEIGHTS")
        .expect("RWKV_WEIGHTS: path to weights.bin from tools/build-rwkv-artifact");
    std::fs::read(path).expect("read weights")
}
