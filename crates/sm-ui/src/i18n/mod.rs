//! crates/sm-ui/src/i18n/mod.rs v1.8.211 — F-4：界面多语言（简体中文默认 → 繁体中文 → English）
//!
//! **语言优先级（全局规范，见 `docs/standards/l10n-standard.md`）**：
//! 1. 简体中文（`zh-CN`，默认）；2. 繁体中文（`zh-TW`）；3. English（`en`）。
//!
//! 设计要点：
//! - 表格驱动：文案见 `table.rs`（每行 `(key, [zh-CN, zh-TW, en])`，**新增文案三语必须齐全**）；
//! - `t(key)` 返回 `&'static str`（静态表，零分配）；缺键**回退 key 本身**（肉眼可见，便于发现漏配）；
//! - 当前语言为宿主层全局单例（`AtomicU8`）：Iced 单窗口、启动时由偏好载入、
//!   设置屏切换即时生效——无多窗口并发冲突，故采用进程级全局而非逐屏传参；
//! - 动态文案用 `tf(key, &[("占位名", 值)])` 做 `{name}` 占位替换（保持译文语序自由）；
//! - 后端返回的枚举值（启动项类型 / 影响等级）经标签映射本地化，
//!   **未知值原样返回**（不编造，与「缺测诚实」红线一致）。

mod table;

use std::sync::atomic::{AtomicU8, Ordering};

/// 界面语言（默认简体中文；落盘键值见 `key()`）。
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum Lang {
    /// 简体中文（默认）。
    #[default]
    ZhCn = 0,
    /// 繁体中文。
    ZhTw = 1,
    /// 英语。
    En = 2,
}

impl Lang {
    /// 全部语言（按优先级排列）。
    pub const ALL: [Lang; 3] = [Lang::ZhCn, Lang::ZhTw, Lang::En];

    /// 持久化键值（BCP-47 风格，落盘用）。
    pub fn key(self) -> &'static str {
        match self {
            Lang::ZhCn => "zh-CN",
            Lang::ZhTw => "zh-TW",
            Lang::En => "en",
        }
    }

    /// 由持久化键值还原；未知键值返回 `None`（调用方回退默认）。
    pub fn from_key(key: &str) -> Option<Self> {
        match key {
            "zh-CN" => Some(Lang::ZhCn),
            "zh-TW" => Some(Lang::ZhTw),
            "en" => Some(Lang::En),
            _ => None,
        }
    }

    /// 语言自述名（各语言始终显示自身原名，不随界面语言翻译）。
    pub fn label(self) -> &'static str {
        match self {
            Lang::ZhCn => "简体中文",
            Lang::ZhTw => "繁體中文",
            Lang::En => "English",
        }
    }
}

/// 当前语言（0=ZhCn / 1=ZhTw / 2=En；越界值按默认处理）。
static CURRENT: AtomicU8 = AtomicU8::new(0);

/// 设置当前界面语言（启动时由偏好载入；设置屏切换时调用）。
pub fn set_lang(lang: Lang) {
    CURRENT.store(lang as u8, Ordering::Relaxed);
}

/// 读取当前界面语言。
pub fn current() -> Lang {
    match CURRENT.load(Ordering::Relaxed) {
        1 => Lang::ZhTw,
        2 => Lang::En,
        _ => Lang::ZhCn,
    }
}

/// 取当前语言的文案；缺键回退 key 本身（肉眼可见，便于发现漏配）。
pub fn t(key: &str) -> &'static str {
    let idx = current() as usize;
    match lookup(key) {
        Some(v) => v[idx],
        None => key,
    }
}

/// 带占位符的动态文案：单趟扫描模板，把 `{name}` 替换为 `pairs` 中的值。
///
/// 不能用多趟 `str::replace`：先插入的值若含后续占位符字面量（例如启动项名
/// 恰好叫 `{action}`），会被后续轮次二次替换，导致文案被用户输入篡改。
/// 单趟扫描写入独立输出缓冲，插入值不参与后续匹配。
pub fn tf(key: &str, pairs: &[(&str, &str)]) -> String {
    let template = t(key);
    let mut out = String::with_capacity(template.len());
    let mut rest = template;
    while let Some(open) = rest.find('{') {
        out.push_str(&rest[..open]);
        let after = &rest[open + 1..];
        let Some(close) = after.find('}') else {
            out.push_str(&rest[open..]);
            return out;
        };
        let name = &after[..close];
        match pairs.iter().find(|(k, _)| *k == name) {
            Some((_, v)) => out.push_str(v),
            None => {
                out.push('{');
                out.push_str(name);
                out.push('}');
            }
        }
        rest = &after[close + 1..];
    }
    out.push_str(rest);
    out
}

/// 表内查找（线性扫描；约百级条目，UI 取文案频度下开销可忽略）。
fn lookup(key: &str) -> Option<&'static [&'static str; 3]> {
    table::STRINGS
        .iter()
        .find(|(k, _)| *k == key)
        .map(|(_, v)| v)
}

/// 启动项类型标签（后端枚举键 → 本地化；未知值原样返回）。
pub fn startup_type_label(raw: &str) -> String {
    match raw {
        "registry" => t("startup.type.registry").to_string(),
        "task" => t("startup.type.task").to_string(),
        "service" => t("startup.type.service").to_string(),
        "folder" => t("startup.type.folder").to_string(),
        _ => raw.to_string(),
    }
}

/// 影响等级标签（后端返回「高/中/低」→ 本地化；未知值原样返回）。
pub fn impact_label(raw: &str) -> String {
    match raw {
        "高" => t("impact.high").to_string(),
        "中" => t("impact.medium").to_string(),
        "低" => t("impact.low").to_string(),
        _ => raw.to_string(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use table::STRINGS;

    #[test]
    fn keys_are_unique() {
        let mut keys: Vec<&str> = STRINGS.iter().map(|(k, _)| *k).collect();
        keys.sort_unstable();
        let n = keys.len();
        keys.dedup();
        assert_eq!(keys.len(), n, "存在重复 key");
    }

    #[test]
    fn every_entry_has_three_langs() {
        for (k, v) in STRINGS {
            for (i, s) in v.iter().enumerate() {
                assert!(!s.is_empty(), "key {k} 第 {i} 语言为空");
            }
        }
    }

    #[test]
    fn lang_key_roundtrip_and_fallback() {
        for l in Lang::ALL {
            assert_eq!(Lang::from_key(l.key()), Some(l));
        }
        assert_eq!(Lang::from_key("xx-YY"), None);
    }

    #[test]
    fn t_falls_back_to_key_when_missing() {
        assert_eq!(t("no.such.key"), "no.such.key");
        // 已知键：默认语言（简体中文）应返回非 key 文本。
        assert_eq!(t("common.refresh"), "刷新");
    }

    #[test]
    fn tf_replaces_named_placeholders() {
        let s = tf(
            "startup.toggled_ok",
            &[("name", "X"), ("action", t("common.enable"))],
        );
        assert!(s.contains("X") && s.contains("启用"));
        // 占位符未提供时保留原样（不 panic）。
        assert!(tf("startup.toggled_ok", &[]).contains("{name}"));
    }

    #[test]
    fn backend_labels_map_known_values_only() {
        assert_eq!(startup_type_label("registry"), "注册表");
        assert_eq!(impact_label("高"), "高");
        assert_eq!(impact_label("未知等级"), "未知等级");
    }
}
