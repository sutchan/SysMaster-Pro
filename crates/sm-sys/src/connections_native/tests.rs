//! crates/sm-sys/src/connections_native/tests.rs v1.8.225 — 字节序回归测试

use super::format::format_addr;

#[test]
fn formats_loopback_and_port_in_network_order() {
    // 127.0.0.1 在内存中为 7F 00 00 01，小端 u32 读作 0x0100007F；端口 80 为 00 50。
    assert_eq!(format_addr(0x0100_007F, 0x0000_5000), "127.0.0.1:80");
}

#[test]
fn formats_non_loopback_and_https_port() {
    // 192.168.1.10 → C0 A8 01 0A；端口 443 → 01 BB。
    assert_eq!(format_addr(0x0A01_A8C0, 0x0000_BB01), "192.168.1.10:443");
}

#[test]
fn formats_zero_port_without_overflow() {
    assert_eq!(format_addr(0, 0), "0.0.0.0:0");
}
