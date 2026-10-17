// src/nav.ts v1.8.168
// 导航与路径数据（单一来源，纯数据无 JSX）：18 条路由路径 + 顶级 10 导航项。
// 对齐 lib/ui/nav_items.dart；M-15 布局与命令面板共用。

/** 18 条路径常量，路由表与导航共用。 */
export const PATHS = {
  /** 顶级 10 屏（对齐 lib/ui/nav_items.dart） */
  dashboard: '/',
  cleaner: '/cleaner',
  process: '/process',
  startup: '/startup',
  network: '/network',
  optimizer: '/optimizer',
  logs: '/logs',
  tasks: '/tasks',
  settings: '/settings',
  about: '/about',
  /** 子页 8 条（对齐各屏 Tab/对话框页） */
  cleanerLargeFiles: '/cleaner/large-files',
  processServices: '/process/services',
  startupRegistry: '/startup/registry',
  networkConnections: '/network/connections',
  networkLatency: '/network/latency',
  optimizerMemory: '/optimizer/memory',
  optimizerGameTurbo: '/optimizer/game-turbo',
  logsArchive: '/logs/archive',
} as const;

export type AppPath = (typeof PATHS)[keyof typeof PATHS];

/** 顶级导航 10 项（mode 对齐 UiMode.simple/expert）。 */
export const TOP_NAV: ReadonlyArray<{
  path: AppPath;
  label: string;
  mode: 'simple' | 'expert';
}> = [
  { path: PATHS.dashboard, label: '系统概览', mode: 'simple' },
  { path: PATHS.cleaner, label: 'C 盘瘦身与清理', mode: 'simple' },
  { path: PATHS.process, label: '进程管理', mode: 'expert' },
  { path: PATHS.startup, label: '启动项管理', mode: 'simple' },
  { path: PATHS.network, label: '网络监控', mode: 'expert' },
  { path: PATHS.optimizer, label: '系统深度优化', mode: 'simple' },
  { path: PATHS.logs, label: '审计日志', mode: 'expert' },
  { path: PATHS.tasks, label: '定时维护任务', mode: 'expert' },
  { path: PATHS.settings, label: '系统设置', mode: 'simple' },
  { path: PATHS.about, label: '关于与架构', mode: 'simple' },
];
