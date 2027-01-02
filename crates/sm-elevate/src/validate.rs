//! crates/sm-elevate/src/validate.rs v1.8.201
//!
//! 严格校验提权参数：拒绝任意命令、越界路径、非法服务名（消除注入面，对齐 SEC-001~010）。
//! 从原 `lib.rs` 拆分（v1.8.179，单一职责：参数校验）。

use crate::ops::WhitelistedOp;

/// 删除/清理白名单根目录（与 M-09 软删白名单一致；越界路径一律拒绝）。
pub const ALLOWED_PATH_PREFIXES: &[&str] =
    &["%TEMP%", "%WINDIR%\\Temp", "%SYSTEMDRIVE%\\Windows\\Temp"];

/// 单个参数字节上限（同时约束日志/命令行放大面）。
const MAX_ARG_BYTES: usize = 1024;

/// 严格校验提权参数：拒绝任意命令、越界路径、非法服务名（消除注入面，对齐 SEC-001~010）。
pub fn validate_args(op: WhitelistedOp, args: &[String]) -> Result<(), String> {
    // 空串会让「字符全合法」的空迭代器 `.all()` 恒真而穿过校验；
    // NUL/控制字符会在 Win32 宽字符 API 处截断值名；超长串放大日志与命令行。
    for a in args {
        if a.is_empty() || a.len() > MAX_ARG_BYTES || a.chars().any(|c| c.is_control()) {
            return Err("提权参数为空、过长或含控制字符，拒绝".into());
        }
    }
    match op {
        WhitelistedOp::CleanJunk | WhitelistedOp::TrimMemory => {
            if !args.is_empty() {
                return Err(format!("{:?} 不接受参数", op));
            }
            Ok(())
        }
        WhitelistedOp::DisableStartupItem => {
            if args.len() != 1 {
                return Err("DisableStartupItem 需要 1 个自启项 id".into());
            }
            // 防御纵深：提权边界处也校验 id（与 sm-sys::startup::toggle_native 对齐）。
            // 拒绝路径遍历片段与目录分隔符；允许来源作用域分隔符 `:`（id 形如 `lnk:user:Name`）。
            let id = &args[0];
            if id.contains("..") || id.contains('\\') || id.contains('/') {
                return Err(format!("非法自启项 id（含路径穿越片段）：{id}"));
            }
            Ok(())
        }
        WhitelistedOp::DeleteFile => {
            if args.len() != 1 {
                return Err("DeleteFile 需要 1 个路径参数".into());
            }
            ensure_whitelisted_path(&args[0])
        }
        WhitelistedOp::SetServiceStart => {
            if args.len() != 2 {
                return Err("SetServiceStart 需要 <服务名> <0|1>".into());
            }
            ensure_service_name(&args[0])?;
            ensure_zero_or_one(&args[1])
        }
    }
}

fn ensure_whitelisted_path(p: &str) -> Result<(), String> {
    if p.contains("..") {
        return Err("路径含遍历片段（..），拒绝".into());
    }
    // 展开 %VAR% 前缀后须落在白名单目录下。
    // v1.8.187（SEC-013·安全）：展开失败（引用变量缺失）一律拒绝，绝不保留 %VAR% 字面量参与匹配，
    // 否则「未展开的输入」与「未展开的前缀」相等 ⇒ fail-open 越权放行。
    let expanded = match expand_env(p) {
        Some(e) => e,
        None => return Err(format!("环境变量缺失，无法展开路径，拒绝：{p}")),
    };
    // 仅做字符串前缀校验无法识别 junction / symlink。解析现存目标（不存在则解析
    // 最近现存父目录）后再比较，链接指向白名单外时 fail-closed。
    let target = resolve_existing_target(std::path::Path::new(&expanded))
        .ok_or_else(|| format!("无法解析目标路径，拒绝：{p}"))?;
    let allowed = ALLOWED_PATH_PREFIXES.iter().any(|pre| {
        // 前缀同样取不到变量 ⇒ 该前缀不参与放行（失败即拒）。
        let pre = match expand_env(pre) {
            Some(e) => e,
            None => return false,
        };
        // canonicalize 后按路径组件比较，不再使用裸字符串前缀。
        let pre = match std::fs::canonicalize(&pre) {
            Ok(v) => v,
            Err(_) => return false,
        };
        // 恰等于白名单目录本身不得放行，必须保留至少一个具体条目。
        target
            .strip_prefix(&pre)
            .is_ok_and(|rest| !rest.as_os_str().is_empty())
    });
    if !allowed {
        return Err(format!("路径越出白名单：{p}"));
    }
    Ok(())
}

/// 解析目标路径；允许末级不存在，但其最近现存父目录必须可解析。
fn resolve_existing_target(path: &std::path::Path) -> Option<std::path::PathBuf> {
    if path.is_absolute() {
        if let Ok(resolved) = std::fs::canonicalize(path) {
            return Some(resolved);
        }
    }
    let mut ancestor = path.to_path_buf();
    let mut suffix = Vec::new();
    loop {
        if ancestor.exists() {
            let mut resolved = std::fs::canonicalize(&ancestor).ok()?;
            for part in suffix.iter().rev() {
                resolved.push(part);
            }
            return Some(resolved);
        }
        suffix.push(ancestor.file_name()?.to_os_string());
        if !ancestor.pop() {
            return None;
        }
    }
}

fn ensure_service_name(s: &str) -> Result<(), String> {
    if !s
        .chars()
        .all(|c| c.is_ascii_alphanumeric() || c == '-' || c == '_')
    {
        return Err(format!("非法服务名：{s}"));
    }
    Ok(())
}

fn ensure_zero_or_one(s: &str) -> Result<(), String> {
    if s != "0" && s != "1" {
        return Err(format!("仅允许 0/1，收到：{s}"));
    }
    Ok(())
}

fn expand_env(s: &str) -> Option<String> {
    // ⚠️ v1.8.178（第 22 轮审查 S-3）：原实现解构出 `val` 却从不使用，
    // 构成 `unused_variables` 告警 ⇒ `cargo clippy -- -D warnings` 直接失败（CI 红）。
    // 且那几个硬编码回退值（`C:\Users\Admin\...`）从未参与判断，属误导性死数据——
    // 白名单必须依赖**真实环境变量**。
    // ⚠️ v1.8.187（SEC-013·安全）：改返回 Option——凡输入引用到的变量缺失即 None（失败即拒），
    // 不再把 %VAR% 字面量留在结果里；否则缺失时「%TEMP%\evil」与白名单前缀「%TEMP%」相等 ⇒ fail-open。
    let mut out = s.to_string();
    for var in ["TEMP", "WINDIR", "SYSTEMDRIVE"] {
        let pat = format!("%{var}%");
        if out.contains(&pat) {
            match std::env::var(var) {
                Ok(v) => out = out.replace(&pat, &v),
                Err(_) => return None,
            }
        }
    }
    Some(out)
}

#[cfg(test)]
mod tests;
