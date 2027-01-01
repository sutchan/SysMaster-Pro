//! crates/sm-ui/build.rs v1.8.225 — PR-02：嵌入 exe 图标与版本资源
//!
//! 版本号只取 Cargo 注入的 `CARGO_PKG_VERSION`（继承根 `Cargo.toml [workspace.package].version`，
//! 由 `scripts/version_sync.mjs` 与根 `VERSION` 同步），禁止在源码 / 资源脚本写死版本字面量。
//! 图标复用仓库既有 `src-tauri/icons/app.ico`（迁移期共用同一份应用图标资产）。
//!
//! `embed_resource::compile(...).manifest_required()`：Windows 上 rc.exe 编译 / 链接失败
//! 必须显式让构建失败，绝不用 `manifest_optional()` 静默产出无版本资源的 exe。

use std::env;
use std::fs;
use std::path::{Path, PathBuf};

fn main() {
    let manifest_dir =
        PathBuf::from(env::var("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR 缺失"));
    let icon = manifest_dir.join("../../src-tauri/icons/app.ico");
    // 图标变更或版本变更都须重新生成资源脚本。
    println!("cargo:rerun-if-changed={}", icon.display());
    println!("cargo:rerun-if-env-changed=CARGO_PKG_VERSION");

    let version = env::var("CARGO_PKG_VERSION").expect("CARGO_PKG_VERSION 缺失");
    let rc_path = write_resource_script(&version, &icon);
    // 仅本机缺 rc.exe 时用于 `cargo check` 类型检查的旁路（CI 不设置该变量，资源失败照旧报错）。
    if std::env::var_os("SM_UI_SKIP_RESOURCE").is_none() {
        embed_resource::compile(&rc_path, embed_resource::NONE)
            .manifest_required()
            .unwrap_or_else(|e| panic!("嵌入 Windows 资源失败（rc.exe / 资源脚本）：{e:?}"));
    }
}

/// RC 字符串内的图标路径：剥掉 `\\?\` 前缀、统一反斜杠，并把每个 `\` 转义成 `\\`。
///
/// rc.exe 按 C 转义解析引号内路径，`\app.ico` 会被读成 `pp.ico` ⇒ RC2135 file not found。
fn rc_icon_path(raw: &str) -> String {
    raw.strip_prefix(r"\\?\")
        .unwrap_or(raw)
        .replace('/', "\\")
        .replace('\\', r"\\")
}

/// 生成资源脚本到 `OUT_DIR`：图标 + `VERSIONINFO`（数值段 x,y,z,0；字符串段 x.y.z）。
fn write_resource_script(version: &str, icon: &Path) -> PathBuf {
    let out_dir = PathBuf::from(env::var("OUT_DIR").expect("OUT_DIR 缺失"));
    let rc_path = out_dir.join("sm_ui.rc");
    let numeric = numeric_version(version);
    let resolved = icon.canonicalize().unwrap_or_else(|_| icon.to_path_buf());
    let raw = resolved.display().to_string();
    // canonicalize 在 Windows 上返回 `\\?\E:\...` 前缀；rc.exe 不识别该前缀，剥掉并统一反斜杠。
    // RC 字符串内 `\a` 等会被当作 C 转义（`\app.ico` → `pp.ico`，RC2135 file not found），
    // 故路径中的反斜杠必须成对转义后再写入资源脚本。
    let icon_path = rc_icon_path(&raw);

    let rc = format!(
        "1 ICON \"{icon}\"\n\
         1 VERSIONINFO\n\
         FILEVERSION {num}\n\
         PRODUCTVERSION {num}\n\
         FILEFLAGSMASK 0x3fL\n\
         FILEFLAGS 0x0L\n\
         FILEOS 0x40004L\n\
         FILETYPE 0x1L\n\
         FILESUBTYPE 0x0L\n\
         BEGIN\n\
         \x20 BLOCK \"StringFileInfo\"\n\
         \x20 BEGIN\n\
         \x20   BLOCK \"040904b0\"\n\
         \x20   BEGIN\n\
         \x20     VALUE \"CompanyName\", \"SysMaster-Pro\"\n\
         \x20     VALUE \"FileDescription\", \"SysMaster-Pro\"\n\
         \x20     VALUE \"FileVersion\", \"{version}\"\n\
         \x20     VALUE \"InternalName\", \"sm-ui\"\n\
         \x20     VALUE \"OriginalFilename\", \"sm-ui.exe\"\n\
         \x20     VALUE \"ProductName\", \"SysMaster-Pro\"\n\
         \x20     VALUE \"ProductVersion\", \"{version}\"\n\
         \x20   END\n\
         \x20 END\n\
         \x20 BLOCK \"VarFileInfo\"\n\
         \x20 BEGIN\n\
         \x20   VALUE \"Translation\", 0x409, 1200\n\
         \x20 END\n\
         END\n",
        icon = icon_path,
        num = numeric,
        version = version,
    );
    fs::write(&rc_path, rc).expect("写入资源脚本失败");
    rc_path
}

/// `X.Y.Z` → `X,Y,Z,0`（第四段固定 0；`-` 预发布后缀取数字前缀，非数字按 0）。
fn numeric_version(version: &str) -> String {
    let mut parts = version.split('.');
    let major = parse_part(parts.next());
    let minor = parse_part(parts.next());
    let patch = parse_part(parts.next());
    format!("{major},{minor},{patch},0")
}

fn parse_part(part: Option<&str>) -> u16 {
    let raw = part.unwrap_or("");
    let digits: String = raw.chars().take_while(|c| c.is_ascii_digit()).collect();
    digits
        .parse::<u16>()
        .ok()
        .filter(|_| !digits.is_empty())
        .unwrap_or(0)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn numeric_version_pads_fourth_component() {
        assert_eq!(numeric_version("1.8.225"), "1,8,225,0");
        assert_eq!(numeric_version("2.0.0-rc.1"), "2,0,0,0");
    }

    #[test]
    fn rc_icon_path_escapes_backslash_and_strips_verbatim_prefix() {
        assert_eq!(
            rc_icon_path(r"\\?\D:\a\SysMaster-Pro\src-tauri\icons\app.ico"),
            r"D:\\a\\SysMaster-Pro\\src-tauri\\icons\\app.ico"
        );
        assert_eq!(
            rc_icon_path("E:/repo/icons/app.ico"),
            r"E:\\repo\\icons\\app.ico"
        );
    }
}
