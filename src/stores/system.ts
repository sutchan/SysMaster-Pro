// src/stores/system.ts v1.8.185
// 系统数据存储 barrel（M-15~M-20 共用）：对外公开路径保持不变（`../stores/system`）。
// v1.8.185（200 行门禁拆分）：实现移至 system/ 子模块——
//   types.ts   状态类型与初始数据
//   actions.ts 动作集（依赖注入 setState/getSnapshot）
//   store.ts   存储核心 + useSystemStore + 测试重置
export { useSystemStore, __resetSystemStoreForTest } from './system/store';
export type { SystemState } from './system/types';
