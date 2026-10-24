//! 不漂移守卫：断言仓库根目录不存在 React/TS/Node 前端工程残留。
//!
//! 一旦 `package.json` / `vite.config.ts` / 根 `src/*.tsx` 等重现，即说明应用前端
//! 回流到非 Rust 实现，此测试（由 CI `cargo test` 自动执行）会判失败，机械拦截
//! 「桌面应用 UI 仅 Rust(Iced)」约束被违反。
//!
//! 允许项（非应用前端）：`site/`（纯 HTML 介绍页）、`docs/design/prototype/`（原型）、
//! `src-tauri/` 与 `crates/*/src/`（Rust 源码）、`scripts/check_version_consistency.mjs`
//! （CI 版本门禁）。

use std::path::Path;

fn repo_root() -> std::path::PathBuf {
    // CARGO_MANIFEST_DIR = <repo>/crates/sm-core
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("..")
        .join("..")
        .canonicalize()
        .expect("resolve repo root")
}

#[test]
fn no_react_ts_node_frontend_at_repo_root() {
    let root = repo_root();
    // 应用前端（React/TS/Node）的标志性文件/目录；任一重现即判定漂移。
    let forbidden = [
        "package.json",
        "package-lock.json",
        "node_modules",
        "vite.config.ts",
        "tsconfig.json",
        "eslint.config.js",
        "vitest.config.ts",
        "vitest.setup.ts",
        "index.html", // 仓库根 index.html = 原 React 入口；site/index.html 不在此列
        "src",        // 仓库根 src/ = 原 React 前端；crates/*/src、src-tauri/src 不在此列
    ];
    let mut drift: Vec<String> = Vec::new();
    for name in forbidden {
        if root.join(name).exists() {
            drift.push(name.to_string());
        }
    }
    assert!(
        drift.is_empty(),
        "检测到非 Rust 应用前端残留（违反『桌面应用 UI 仅 Rust(Iced)』约束）：{:?}\n\
         若确为有意引入，请同步更新 docs/openspec/AGENTS.md 硬约束并移除本守卫。",
        drift
    );
}
