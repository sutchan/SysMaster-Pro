//! crates/sm-sys/src/metrics/ping/tests.rs v1.8.218
//!
//! `ping.rs` 的单元测试（200 行门禁外移：GBK 修复后 ping.rs 达 208 行触发
//! `check_large_files` 阻断，按项目既有模式 maintenance/mod.rs → maintenance/tests.rs
//! 将测试外移为子模块，保私有函数访问）。公开 API 与行为不变。
//!
//! 覆盖：中英文回显解析、低延迟判 0、小数取整、缺测不造数、回环/不可达探测路径，
//! 以及 GBK(CP936) 字节级回显回归（v1.8.193）。

use std::process::{Command, Stdio};
use std::time::{Duration, Instant};

use super::probe::validate_ping_target;
use super::{parse_ping_ms, parse_ping_ms_bytes, probe_network_latency};

#[test]
fn parses_chinese_and_english_echo() {
    // 无标记文本不得凭空造数（缺测 = None）。
    assert_eq!(parse_ping_ms("往返延迟的估计值为 12 ms"), None);
    assert_eq!(
        parse_ping_ms("  来自 192.168.1.1 的回复: 时间=14ms TTL=64"),
        Some(14)
    );
    assert_eq!(
        parse_ping_ms("Reply from 10.0.0.1: bytes=32 time=7ms TTL=128"),
        Some(7)
    );
}

#[test]
fn parses_sub_millisecond_echo_as_zero() {
    // 回归用例：第 28 轮修复前这两种回显均返回 None。
    assert_eq!(
        parse_ping_ms("来自 127.0.0.1 的回复: 时间<1ms TTL=64"),
        Some(0)
    );
    assert_eq!(
        parse_ping_ms("Reply from 127.0.0.1: time<1ms TTL=128"),
        Some(0)
    );
}

#[test]
fn parses_float_echo() {
    assert_eq!(parse_ping_ms("time=4.2ms TTL=64"), Some(4));
}

#[test]
fn parses_sub_unit_float_as_zero() {
    // 0 < v < 1ms 同样取 0（真实测量的下限语义，非缺测）。
    assert_eq!(parse_ping_ms("时间=0.5ms TTL=64"), Some(0));
    assert_eq!(parse_ping_ms("time=0.75ms TTL=64"), Some(0));
}

#[test]
fn returns_none_when_marker_has_no_digits() {
    // 标记后直到串尾都无可解析数字 ⇒ None，不凭空造数（覆盖 parse().ok()? 的 None 分支）。
    // 注：旧文本版 trim_start_matches 会跳过所有非数字字符，故此处不能用带 TTL 的串（会取到 TTL 值）。
    assert_eq!(parse_ping_ms("时间=ms"), None);
    assert_eq!(parse_ping_ms("time=T"), None);
}

#[cfg(windows)]
#[test]
fn probe_loopback_succeeds_with_low_latency() {
    // 127.0.0.1 回环必通：低延迟回显 ⇒ Some(0)，message=ok（覆盖 probe_network_latency 成功路径）。
    let r = probe_network_latency("127.0.0.1".to_string()).expect("ping 127.0.0.1 应成功");
    assert_eq!(r.target, "127.0.0.1");
    assert!(r.ping_ms.is_some(), "回环应测得延迟（低延迟为 0）");
    assert_eq!(r.message, "ok");
}

#[test]
fn parses_real_gbk_echo_bytes() {
    // 回归用例（v1.8.193）：中文 Windows ping.exe 回环输出为 GBK(CP936) 原始字节
    // （本机实采，hexdump 逐字节核对）。旧实现 read_to_string 严格 UTF-8 读取
    // 整体失败 ⇒ 文本为空 ⇒ None ⇒ 回环恒「未测得」。字节级解析按 CP936 标记
    // 「时间」（CA B1 BC E4）定位，后续 ASCII 数字/`<`/`ms` 各编码一致。
    // 片段：\r\n 正在 Ping 127.0.0.1 具有 32 字节的数据:\r\n
    //       来自 127.0.0.1 的回复: 字节=32 时间<1ms TTL=128\r\n
    let raw: &[u8] = b"\r\n\xd5\xfd\xd4\xda Ping 127.0.0.1 \xbe\xdf\xd3\xd0 32 \
\xd7\xd6\xbd\xda\xb5\xc4\xca\xfd\xbe\xdd:\r\n\xc0\xb4\xd7\xd4 127.0.0.1 \
\xb5\xc4\xbb\xd8\xb8\xb4: \xd7\xd6\xbd\xda=32 \xca\xb1\xbc\xe4<1ms TTL=128\r\n";
    assert_eq!(parse_ping_ms_bytes(raw), Some(0));
}

#[test]
fn parses_gbk_echo_with_equals_and_digits() {
    // GBK 回显的 `时间=14ms` 形态（非低延迟）：CP936 标记 + ASCII 数字同样可解析。
    // 片段：… 时间=14ms TTL=64
    let raw: &[u8] = b"\xca\xb1\xbc\xe4=14ms TTL=64";
    assert_eq!(parse_ping_ms_bytes(raw), Some(14));
}

#[cfg(windows)]
#[test]
fn probe_unreachable_reports_none_not_fabricated() {
    // RFC 5737 TEST-NET-1 不可达：ping 失败 ⇒ ping_ms=None、message 如实标注（覆盖失败路径，不造数）。
    let r = probe_network_latency("192.0.2.1".to_string()).expect("失败也应返回 Ok");
    assert_eq!(r.ping_ms, None);
    assert!(r.message.contains("失败"), "应如实标注失败：{}", r.message);
}

#[test]
fn validate_target_accepts_hostname_and_ip_literals() {
    // 合法形态：主机名 / IPv4 / IPv6 字面量。
    assert!(validate_ping_target("127.0.0.1").is_ok());
    assert!(validate_ping_target("example.com").is_ok());
    assert!(validate_ping_target("my-host_01").is_ok());
    assert!(validate_ping_target("::1").is_ok());
    assert!(validate_ping_target("fe80::1").is_ok());
}

#[test]
fn validate_target_rejects_illegal_forms_fail_closed() {
    // F-3：空白 / 控制字符 / shell 元字符 / 路径分隔符一律拒绝。
    assert!(validate_ping_target("").is_err());
    assert!(validate_ping_target(" ").is_err());
    assert!(validate_ping_target(" example.com").is_err());
    assert!(validate_ping_target("example.com ").is_err());
    assert!(validate_ping_target("a&b").is_err());
    assert!(validate_ping_target("a|b").is_err());
    assert!(validate_ping_target("a;calc").is_err());
    assert!(validate_ping_target("../../etc/passwd").is_err());
    assert!(validate_ping_target("a\nb").is_err());
    assert!(validate_ping_target(&"a".repeat(256)).is_err());
    // PR-23：`-` 开头目标会被 ping.exe 当作选项，必须拒绝。
    assert!(validate_ping_target("-n").is_err());
    assert!(validate_ping_target("-w").is_err());
    assert!(validate_ping_target("-").is_err());
}

#[test]
fn probe_rejects_illegal_target_before_spawning() {
    // 非法目标必须在**派生进程之前**被拒（返回 Err），不产生「ping 失败」歧义。
    let err = probe_network_latency("a&calc".to_string()).expect_err("非法目标应返回 Err");
    assert!(err.contains("非法字符"), "应如实标注非法字符：{err}");
}

#[cfg(windows)]
#[test]
fn wait_with_deadline_kills_hanging_child() {
    // PR-23 DoD「挂起」路径：子进程不退出时，必须在截止时间被 kill 并回收，不留孤儿。
    // `ping -t 127.0.0.1` 会一直循环（回环必有应答），是稳定的「挂起」夹具。
    let mut child = Command::new("ping.exe")
        .args(["-t", "127.0.0.1"])
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .expect("应能启动 ping.exe -t");

    let started = Instant::now();
    let outcome = super::probe::wait_with_deadline(&mut child, Duration::from_millis(400))
        .expect("等待本身不应报错");
    assert!(outcome.is_none(), "挂起子进程应在超时分支返回 None");
    assert!(
        started.elapsed() < Duration::from_secs(5),
        "超时等待耗时异常：{:?}",
        started.elapsed()
    );
    assert!(
        child.try_wait().expect("try_wait 应可调用").is_some(),
        "被 kill 的子进程必须已被回收，否则留下孤儿进程"
    );
}
