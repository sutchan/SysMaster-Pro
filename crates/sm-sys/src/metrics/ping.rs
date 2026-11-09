//! crates/sm-sys/src/metrics/ping.rs v1.8.203
//!
//! 网络延迟测速（经系统 ping.exe，非 PowerShell，无注入面）。从 `metrics.rs` 拆分（v1.8.182）。
//! 非 `native` 门控：原生/非原生均可用。
//!
//! v1.8.193（GBK 回显解码修复）：`probe_network_latency` 旧实现用 `read_to_string`
//! **严格 UTF-8** 读 ping.exe stdout；中文 Windows 回显为 GBK(CP936) ⇒ 读取整体失败
//! ⇒ 文本为空 ⇒ `ping_ms=None`，表现为「中文系统回环/网关恒测不出延迟」。现改为读
//! **原始字节**并下沉到字节级解析：标记「时间」同时匹配 UTF-8 与 CP936 两种字节序，
//! 数字/分隔符（`=`/`<`/`ms`/`TTL`）为 ASCII、各编码字节一致，故无需引入解码依赖。

use std::io::Read;
use std::process::Command;

use sm_core::models::LatencyResult;

/// 网络延迟测速（M-06/M-10 补充）。
///
/// 经系统 `ping.exe` 单次探测。**非 PowerShell**；目标以独立参数传入（`Command::arg`），
/// 不经 shell 拼接，规避命令注入面。无 windows-rs 依赖，原生/非原生均可用。
///
/// 解析按中/英文回显（`时间` / `time`）尽力提取毫秒；解析失败则 `ping_ms=None`
/// （如实「未测得」），不伪装 0。
pub fn probe_network_latency(target: String) -> Result<LatencyResult, String> {
    // F-3（v1.8.203）：目标语义校验前置，fail-closed。目标虽以独立参数传入
    // （无 shell 注入面），但空白 / 控制字符 / shell 元字符 / 路径分隔符等异常目标
    // 仍不应透传给外部进程——否则「ping 失败」会被误读为「网络不通」。
    validate_ping_target(&target)?;
    let mut child = Command::new("ping.exe")
        .args(["-n", "1", "-w", "1000", &target])
        .stdout(std::process::Stdio::piped())
        .stderr(std::process::Stdio::piped())
        .spawn()
        .map_err(|e| format!("启动 ping.exe 失败：{e}"))?;
    // ⚠️ v1.8.193：读原始字节而非严格 UTF-8 字符串——中文 Windows 的 ping.exe
    // 输出 GBK(CP936)，read_to_string 会整体失败（InvalidData）导致文本为空、
    // 延迟恒为 None。字节级解析见 parse_ping_ms_bytes。
    let mut raw: Vec<u8> = Vec::new();
    if let Some(mut s) = child.stdout.take() {
        let _ = s.read_to_end(&mut raw);
    }
    let status = child.wait().map_err(|e| format!("等待 ping 失败：{e}"))?;
    if !status.success() {
        return Ok(LatencyResult {
            target: target.clone(),
            ping_ms: None,
            message: format!("ping {target} 失败/超时"),
        });
    }
    let ping_ms = parse_ping_ms_bytes(&raw);
    Ok(LatencyResult {
        target,
        ping_ms,
        message: if ping_ms.is_some() {
            "ok".into()
        } else {
            "ok(未解析到延迟)".into()
        },
    })
}

/// 测速目标语义校验（F-3）：仅接受「主机名 / IPv4 / IPv6」字面形态。
///
/// **fail-closed**：空白、控制字符、shell 元字符、路径分隔符等一律拒绝并返回 `Err`，
/// 由调用方如实呈现为「目标非法」，而非让外部进程静默失败后被误读为「网络不通」。
/// 允许字符集：`[A-Za-z0-9]` 与 `.` `-` `:` `_`（覆盖 IPv6 字面量与常见主机名）。
pub fn validate_ping_target(target: &str) -> Result<(), String> {
    if target.is_empty() {
        return Err("测速目标为空".into());
    }
    if target.len() > 255 {
        return Err("测速目标过长（>255 字节）".into());
    }
    if target.trim() != target {
        return Err("测速目标含首尾空白".into());
    }
    for ch in target.chars() {
        let ok = ch.is_ascii_alphanumeric() || matches!(ch, '.' | '-' | ':' | '_');
        if !ok {
            return Err(format!("测速目标含非法字符：{ch}"));
        }
    }
    Ok(())
}

/// 从 ping 回显文本中提取毫秒数（中文 `时间`、英文 `time`/`Time`）。
///
/// ⚠️ v1.8.186（第 28 轮审查 C-2）修复**低延迟回显整条失配**：
/// 旧实现的标记写死为 `时间=` / `time=` / `Time=`（**必须紧跟等号**），而 Windows
/// 在延迟极低（本机回环、同一网段网关——恰恰是最常见的测速目标）时回显为
/// `时间<1ms` / `time<1ms`，**根本没有等号** ⇒ `find` 三个标记全部落空 ⇒ 返回 `None`。
/// 表现为「ping 本机/网关恒显示未接入」，且越是低延迟越测不出，属自相矛盾。
///
/// 现改为：① 标记去掉必须紧跟 `=` 的假设；② 标记后若为 `<`（小于某值语义）直接判0；
/// ③ 其余情况跳过非数字分隔符后取首段数字（兼容 `时间=14ms` / `time=4.2ms`）。
///
/// v1.8.193：实体下沉为字节级 [`parse_ping_ms_bytes`]（兼容 GBK 回显），本函数
/// 仅为文本入口（测试直接以 `text.as_bytes()` 调字节版，故不保留该包装以免死代码）。
#[cfg(test)]
fn parse_ping_ms(text: &str) -> Option<i64> {
    parse_ping_ms_bytes(text.as_bytes())
}

/// 字节级解析（v1.8.193）：兼容 UTF-8 与中文 Windows GBK(CP936) 两种回显编码。
///
/// 标记字节序：
/// - 英文 `time` / `Time`：纯 ASCII，两种编码下字节一致；
/// - 中文「时间」：UTF-8 为 `E6 97 B6 E9 97 B4`，CP936 为 `CA B1 BC E4`——两者都匹配，
///   任一编码回显均可定位；标记之后的数字与 `<`/`=`/`ms`/`TTL` 均为 ASCII，无需解码。
fn parse_ping_ms_bytes(raw: &[u8]) -> Option<i64> {
    // 中文标记优先（与原实现顺序一致：时间 → time → Time）。
    const SHI_JIAN_UTF8: &[u8] = "\u{65f6}\u{95f4}".as_bytes();
    const SHI_JIAN_CP936: [u8; 4] = [0xCA, 0xB1, 0xBC, 0xE4];
    for m in [SHI_JIAN_UTF8, &SHI_JIAN_CP936[..], b"time", b"Time"] {
        if let Some(pos) = find_subslice(raw, m) {
            return parse_after_marker(raw, pos + m.len());
        }
    }
    None
}

/// 在字节串中找子串首位置（无重叠语义需求，线性扫描足矣）。
///
/// ⚠️ v1.8.201 修复：当 `haystack` 短于 `needle`（如 ping 成功但 stdout 异常为空）时，
/// 直接调 `windows(needle.len())` 会 panic（`slice len is less than window len`）。
/// 现前置长度守卫，短于 needle 直接返回 `None`，消除潜在崩溃。
fn find_subslice(haystack: &[u8], needle: &[u8]) -> Option<usize> {
    if needle.is_empty() || haystack.len() < needle.len() {
        return None;
    }
    haystack.windows(needle.len()).position(|w| w == needle)
}

/// 标记之后取延迟值：`<` 开头判 0（小于 1ms 的上限语义）；否则跳过非数字
/// 分隔符取首段数字（可含小数），`<1.0` 取 0。无数可解析则 `None`（不造数）。
fn parse_after_marker(raw: &[u8], pos: usize) -> Option<i64> {
    let rest = raw.get(pos..)?;
    if rest.first() == Some(&b'<') {
        return Some(0);
    }
    let start = rest.iter().position(|c| c.is_ascii_digit() || *c == b'.')?;
    let digits = &rest[start..];
    let end = digits
        .iter()
        .position(|c| !c.is_ascii_digit() && *c != b'.')
        .unwrap_or(digits.len());
    let v: f64 = std::str::from_utf8(&digits[..end]).ok()?.parse().ok()?;
    Some(if v < 1.0 { 0 } else { v as i64 })
}

// 单元测试外移见 `ping/tests.rs`（200 行门禁拆分模式，同 maintenance/mod.rs → maintenance/tests.rs）。
#[cfg(test)]
mod tests;
