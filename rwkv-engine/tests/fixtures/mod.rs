use std::sync::OnceLock;

pub(super) fn weights_bytes() -> &'static [u8] {
    static WEIGHTS: OnceLock<Vec<u8>> = OnceLock::new();
    WEIGHTS.get_or_init(|| {
        let path = std::env::var("RWKV_WEIGHTS")
            .expect("RWKV_WEIGHTS: path to weights.bin from tools/build-rwkv-artifact");
        std::fs::read(path).expect("read weights")
    })
}
