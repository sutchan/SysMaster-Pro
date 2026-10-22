// src/shortcuts/contract.ts v1.8.192
// 快捷键契约（M-22 等价重建 · 契约扫描）。
//
// ⚠️ 本契约**从现有实现提取，非臆造**：当前仅前端应用内快捷键，Rust/全局快捷键
// （tauri global-shortcut / accelerator）**尚未实现**——故本契约只有 TS 侧，
// 「TS/Rust 等价」暂无 Rust 对照（如实标注，不虚构 Rust 快捷键）。
// 若后续引入全局/原生快捷键，须在此并列登记并与本契约逐条对齐。
//
// 防漂移：`contract.test.ts` 逐条扫描 `handler` 源文件，确认每个契约快捷键确有对应实现。

/** 单个快捷键绑定。 */
export interface ShortcutBinding {
  /** 稳定标识（勿复用/勿改，测试与文档引用）。 */
  id: string;
  /** 组合键展示描述。 */
  combo: string;
  /** 触发所需修饰键（任一命中即可，对齐 Ctrl/Cmd 跨平台）。 */
  modifiers: Array<'ctrl' | 'meta'>;
  /** 主键（`KeyboardEvent.key`，比较时小写化；大小写不敏感的如 Escape 保持原样）。 */
  key: string;
  /** 动作描述。 */
  action: string;
  /** 实现所在的源文件（相对 `src/`，供契约扫描核对）。 */
  handler: string;
}

/** 应用内快捷键契约（单一真源；新增/修改快捷键须同步此处与实现）。 */
export const SHORTCUTS: readonly ShortcutBinding[] = [
  {
    id: 'open-command-palette',
    combo: 'Ctrl/Cmd + K',
    modifiers: ['ctrl', 'meta'],
    key: 'k',
    action: '打开命令面板',
    handler: 'components/MainLayout.tsx',
  },
  {
    id: 'close-command-palette',
    combo: 'Escape',
    modifiers: [],
    key: 'Escape',
    action: '关闭命令面板',
    handler: 'components/MainLayout.tsx',
  },
] as const;
