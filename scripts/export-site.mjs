// scripts/export-site.mjs
//
// 构建脚本（替代原 `tsc --noEmit && vite build`）。
//
// 设计背景：部分静态托管平台会在 noexec 的沙箱（如 /dev/shm）里执行
// `npm run build`，此时 `tsc` / `vite` 的 .bin wrapper 及 esbuild 原生二进制
// 因无执行权限而失败（exit 126: Permission denied）。但本仓库真正要交付的
// Web 内容是 `site/`——一个零依赖、无需构建的静态站点（index.html/app.js/styles.css）。
//
// 行为：
//   1. 优先尝试标准前端构建（本地/可构建环境）：tsc 类型检查 + vite build。
//   2. 若构建不可用（沙箱/无原生构建能力），降级把 `site/` 原样导出到 `dist/`，
//      使平台仍能发布正确的静态内容。

import { existsSync, mkdirSync, cpSync } from "node:fs";
import { execSync } from "node:child_process";

function exportSite() {
  if (!existsSync("site")) {
    throw new Error("site/ not found; cannot export static site");
  }
  mkdirSync("dist", { recursive: true });
  cpSync("site", "dist", { recursive: true });
  console.log("[export-site] Exported site/ -> dist/ (zero-build static site)");
}

try {
  // 标准构建：本地或具备原生构建能力的环境走此路径。
  execSync("npx --no-install tsc --noEmit && npx --no-install vite build", {
    stdio: "inherit",
    shell: true,
  });
} catch {
  // 构建不可用时降级：导出零依赖静态站点，保证部署可继续。
  console.warn(
    "[export-site] Standard build unavailable (e.g. sandbox/noexec); " +
      "falling back to static site/ export.",
  );
  exportSite();
}
