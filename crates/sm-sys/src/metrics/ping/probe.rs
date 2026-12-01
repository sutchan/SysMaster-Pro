//! crates/sm-sys/src/metrics/ping/probe.rs v1.8.218
//!
//! 从 `ping.rs` 按 200 行门禁拆出：进程派生、超时等待、目标校验。
//! 解析仍留在父模块 `ping.rs`（`parse_ping_ms_bytes`），本模块只经 `super::` 调用。

use std::io::Read;
use std::process::{Child, Command, ExitStatus, Stdio};
use std::sync::mpsc;
use std::thread;
use std::time::{Duration, Instant};

use sm_core::models::LatencyResult;

/// 等待 ping.exe 退出的硬上限（含进程启动开销）。
const WAIT_TIMEOUT: Duration = Duration::from_millis(1500);
/// stdout 读取上限：ping 单次回显远小于此，防止异常输出撑爆内存。
const MAX_STDOUT_BYTES: u64 = 64 * 1024;

/// PR-23：在截止时间内等待子进程退出；超时即 `kill` + 回收，返回 `None`。
///
/// 拆成独立函数，是为了让「子进程挂起」这条时间路径能被单测直接驱动
/// （`tests.rs::wait_with_deadline_kills_hanging_child`），而不必依赖 ping 的异常行为。
pub(super) fn wait_with_deadline(
    child: &mut Child,
    timeout: Duration,
) -> Result<Option<ExitStatus>, String> {
    let deadline = Instant::now() + timeout;
    loop {
        match child.try_wait() {
            Ok(Some(status)) => return Ok(Some(status)),
            Ok(None) => {
                if Instant::now() >= deadline {
                    // 先 kill 再 wait，确保不留下孤儿进程。
                    let _ = child.kill();
                    let _ = child.wait();
                    return Ok(None);
                }
                thread::sleep(Duration::from_millis(25));
            }
            Err(e) => {
                let _ = child.kill();
                let _ = child.wait();
                return Err(format!("等待 ping 失败：{e}"));
            }
        }
    }
}

/// 网络延迟测速（M-06/M-10 补充）。
///
/// 经系统 `ping.exe` 单次探测。**非 PowerShell**；目标以独立参数传入（`Command::arg`），
/// 不经 shell 拼接，规避命令注入面。无 windows-rs 依赖，原生/非原生均可用。
///
/// 解析按中/英文回显（`时间` / `time`）尽力提取毫秒；解析失败则 `ping_ms=None`
/// （如实「未测得」），不伪装 0。
///
/// PR-23（v1.8.218）：stdout 由独立线程读取，主线程用 `try_wait` + 截止时间等待；
/// 超时即 `kill` 并回收子进程，避免 ping.exe 异常挂起拖住调用方。
pub fn probe_network_latency(target: String) -> Result<LatencyResult, String> {
    // F-3（v1.8.203）：目标语义校验前置，fail-closed。目标虽以独立参数传入
    // （无 shell 注入面），但空白 / 控制字符 / shell 元字符 / 路径分隔符等异常目标
    // 仍不应透传给外部进程——否则「ping 失败」会被误读为「网络不通」。
    validate_ping_target(&target)?;
    let mut child = Command::new("ping.exe")
        .args(["-n", "1", "-w", "1000", &target])
        .stdout(Stdio::piped())
        // stderr 不读取也不保留：若保留管道且不消费，子进程可能因管道写满而阻塞。
        .stderr(Stdio::null())
        .spawn()
        .map_err(|e| format!("启动 ping.exe 失败：{e}"))?;

    // stdout 必须与等待并行读取：先 `read_to_end` 再 `wait` 会在进程挂起时永久阻塞。
    let (tx, rx) = mpsc::channel::<Vec<u8>>();
    if let Some(out) = child.stdout.take() {
        let _ = thread::spawn(move || {
            let mut raw = Vec::new();
            let _ = out.take(MAX_STDOUT_BYTES).read_to_end(&mut raw);
            let _ = tx.send(raw);
        });
    } else {
        let _ = tx.send(Vec::new());
    }

    let status = wait_with_deadline(&mut child, WAIT_TIMEOUT)?;

    // ⚠️ v1.8.193：读原始字节而非严格 UTF-8 字符串——中文 Windows 的 ping.exe
    // 输出 GBK(CP936)，read_to_string 会整体失败（InvalidData）导致文本为空、
    // 延迟恒为 None。字节级解析见 `super::parse_ping_ms_bytes`。
    let raw = rx
        .recv_timeout(Duration::from_millis(500))
        .unwrap_or_default();

    let Some(status) = status else {
        return Ok(LatencyResult {
            target,
            ping_ms: None,
            message: format!("ping 超时（{}ms）已终止", WAIT_TIMEOUT.as_millis()),
        });
    };
    if !status.success() {
        return Ok(LatencyResult {
            target: target.clone(),
            ping_ms: None,
            message: format!("ping {target} 失败/超时"),
        });
    }
    let ping_ms = super::parse_ping_ms_bytes(&raw);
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
    // PR-23：拒绝 `-` 开头目标，避免被 ping.exe 解析成选项（如 `-n` / `-w`）。
    if target.starts_with('-') {
        return Err("测速目标不得以 '-' 开头（避免被解析为 ping 选项）".into());
    }
    for ch in target.chars() {
        let ok = ch.is_ascii_alphanumeric() || matches!(ch, '.' | '-' | ':' | '_');
        if !ok {
            return Err(format!("测速目标含非法字符：{ch}"));
        }
    }
    Ok(())
}
