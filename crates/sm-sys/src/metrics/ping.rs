//! crates/sm-sys/src/metrics/ping.rs v1.8.182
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

/// 从 ping 回显文本中提取毫秒数（中文 `时间=`, 英文 `time=`）。
fn parse_ping_ms(text: &str) -> Option<i64> {
    let markers = ["时间=", "time=", "Time="];
    for m in markers {
        if let Some(pos) = text.find(m) {
            let rest = &text[pos + m.len()..];
            // 取首段数字（可能含小数，如 4ms / <1ms / 4.2 ms）。
            let digits: String = rest
                .chars()
                .take_while(|c| c.is_ascii_digit() || *c == '.')
                .collect();
            let v: f64 = digits.parse().ok()?;
            // 部分回显为 "<1ms" → 取 0。
            return Some(if v < 1.0 { 0 } else { v as i64 });
        }
    }
    None
}
