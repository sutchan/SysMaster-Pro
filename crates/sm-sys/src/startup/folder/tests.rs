//! 启动文件夹源单测：`.lnk` 枚举、id 作用域，以及禁用 / 启用真实文件移动。

use super::{folder_items_in, startup_folder_items, toggle_in_dir};

struct TempDir(std::path::PathBuf);

impl TempDir {
    fn new(tag: &str) -> Self {
        let p =
            std::env::temp_dir().join(format!("SysMasterFolderTest-{}-{tag}", std::process::id()));
        let _ = std::fs::remove_dir_all(&p);
        std::fs::create_dir_all(&p).expect("应能创建临时目录");
        Self(p)
    }
    fn path(&self) -> &std::path::Path {
        &self.0
    }
    fn str(&self) -> String {
        self.0.to_string_lossy().to_string()
    }
}

impl Drop for TempDir {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

#[test]
fn folder_items_carry_scope_prefixed_ids_and_skip_non_lnk() {
    let dir = TempDir::new("enum");
    std::fs::write(dir.path().join("Alpha.lnk"), b"x").unwrap();
    std::fs::write(dir.path().join("notes.txt"), b"x").unwrap();
    std::fs::create_dir_all(dir.path().join("Sub")).unwrap();
    let items = folder_items_in(&dir.str(), "user");
    assert_eq!(items.len(), 1, "仅 .lnk 应被枚举：{:?}", items.len());
    let it = &items[0];
    assert_eq!(it.id, "lnk:user:Alpha");
    assert_eq!(it.name, "Alpha");
    assert_eq!(it.item_type, "folder");
    assert!(it.is_enabled, "启动文件夹中的项默认启用");
    assert!(it.path.ends_with("Alpha.lnk"));
    // 作用域不同 ⇒ id 必须不同，否则开关会误操作用户目录。
    let all = folder_items_in(&dir.str(), "all");
    assert_eq!(all[0].id, "lnk:all:Alpha");
    assert_ne!(items[0].id, all[0].id);
}

#[test]
fn folder_enumeration_tolerates_missing_dir() {
    let missing = std::env::temp_dir().join("SysMasterFolderTest-no-such-dir-9f3c");
    assert!(folder_items_in(&missing.to_string_lossy(), "user").is_empty());
}

#[test]
fn toggle_moves_lnk_into_disabled_sibling_and_back() {
    let dir = TempDir::new("toggle");
    let active = dir.path().join("Beta.lnk");
    std::fs::write(&active, b"x").unwrap();
    let disabled = dir.path().join("Disabled").join("Beta.lnk");

    // 禁用 ⇒ 移入 Disabled，且原位置不再存在。
    assert_eq!(toggle_in_dir(&dir.str(), "Beta", false).unwrap(), "ok");
    assert!(disabled.exists(), "禁用后应落到 Disabled 子目录");
    assert!(!active.exists(), "禁用后启动文件夹内不应残留");

    // 重复禁用 ⇒ 幂等成功，不因源已移走报错。
    assert_eq!(toggle_in_dir(&dir.str(), "Beta", false).unwrap(), "ok");

    // 启用 ⇒ 移回启动文件夹，备份文件消失。
    assert_eq!(toggle_in_dir(&dir.str(), "Beta", true).unwrap(), "ok");
    assert!(active.exists(), "启用后应回到启动文件夹");
    assert!(!disabled.exists(), "启用后 Disabled 内不应残留");
}

#[test]
fn toggle_enable_is_idempotent_for_absent_item() {
    let dir = TempDir::new("absent");
    // 既不在启动文件夹也不在 Disabled ⇒ 启用视为已完成（不制造幻影文件）。
    assert_eq!(toggle_in_dir(&dir.str(), "Gamma", true).unwrap(), "ok");
    assert!(!dir.path().join("Gamma.lnk").exists());
}

#[test]
fn startup_folder_items_use_known_scopes() {
    // 真实启动文件夹只读枚举：条目形态必须与 id 作用域约定一致。
    for it in startup_folder_items() {
        assert_eq!(it.item_type, "folder");
        assert!(
            it.id.starts_with("lnk:user:") || it.id.starts_with("lnk:all:"),
            "id 必须带作用域：{}",
            it.id
        );
        assert!(it.is_enabled);
        assert!(it.path.ends_with(".lnk"));
    }
}
