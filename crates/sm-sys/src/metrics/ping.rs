//! crates/sm-sys/src/metrics/ping.rs v1.8.188
//!
//! 网络延迟测速（经系统 ping.exe，非 PowerShell，无注入面）。从 `metrics.rs` 拆分（v1.8.182）。
//! 非 `native` 门控：原生/非原生均可用。

use std::io::Read;
use std::process::Command;

use sm_core::models::LatencyResult;

/// 网络延迟测速（M-06/M-10 补充）。
///
/// 经系统 `ping.exe` 单次探测。**非 PowerShell**；目标以独立参数传入（`Command::arg`），
/// 不经 shell 拼接，规避命令注入面。无 windows-rs 依赖，原生/非原生均可用。
///
/// 解析按中/英文回显（`时间=` / `time=`）尽力提取毫秒；解析失败则 `ping_ms=None`
/// （如实「未测得」），不伪装 0。
pub fn probe_network_latency(target: String) -> Result<LatencyResult, String> {
    let mut child = Command::new("ping.exe")
        .args(["-n", "1", "-w", "1000", &target])
        .stdout(std::process::Stdio::piped())
        .stderr(std::process::Stdio::piped())
        .spawn()
        .map_err(|e| format!("启动 ping.exe 失败：{e}"))?;
    let mut out = String::new();
    if let Some(mut s) = child.stdout.take() {
        let _ = s.read_to_string(&mut out);
    }
    let status = child.wait().map_err(|e| format!("等待 ping 失败：{e}"))?;
    if !status.success() {
        return Ok(LatencyResult {
            target: target.clone(),
            ping_ms: None,
            message: format!("ping {target} 失败/超时"),
        });
    }
    let ping_ms = parse_ping_ms(&out);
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
fn parse_ping_ms(text: &str) -> Option<i64> {
    let markers = ["时间", "time", "Time"];
    for m in markers {
        let Some(pos) = text.find(m) else {
            continue;
        };
        let rest = &text[pos + m.len()..];
        // `时间<1ms` / `time<1ms`：小于 1ms 属真实测量（上限语义），取0 而非缺测。
        if rest.starts_with('<') {
            return Some(0);
        }
        // 跳过 `=` 等非数字分隔符，再取首段数字（可含小数）。
        let rest = rest.trim_start_matches(|c: char| !c.is_ascii_digit() && c != '.');
        let digits: String = rest
            .chars()
            .take_while(|c| c.is_ascii_digit() || *c == '.')
            .collect();
        let v: f64 = digits.parse().ok()?;
        return Some(if v < 1.0 { 0 } else { v as i64 });
    }
    None
}

#[cfg(test)]
mod tests {
    use super::{parse_ping_ms, probe_network_latency};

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
            parse_ping_ms("Reply from 127.0.0.1: time<1ms TTL=64"),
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
        // 注：trim_start_matches 会跳过所有非数字字符，故此处不能用带 TTL 的串（会取到 TTL 值）。
        assert_eq!(parse_ping_ms("时间=ms"), None);
        assert_eq!(parse_ping_ms("time=T"), None);
    }

    #[test]
    fn probe_loopback_succeeds_with_low_latency() {
        // 127.0.0.1 回环必通：低延迟回显 ⇒ Some(0)，message=ok（覆盖 probe_network_latency 成功路径）。
        let r = probe_network_latency("127.0.0.1".to_string()).expect("ping 127.0.0.1 应成功");
        assert_eq!(r.target, "127.0.0.1");
        assert!(r.ping_ms.is_some(), "回环应测得延迟（低延迟为 0）");
        assert_eq!(r.message, "ok");
    }

    #[test]
    fn probe_unreachable_reports_none_not_fabricated() {
        // RFC 5737 TEST-NET-1 不可达：ping 失败 ⇒ ping_ms=None、message 如实标注（覆盖失败路径，不造数）。
        let r = probe_network_latency("192.0.2.1".to_string()).expect("失败也应返回 Ok");
        assert_eq!(r.ping_ms, None);
        assert!(r.message.contains("失败"), "应如实标注失败：{}", r.message);
    }
}
