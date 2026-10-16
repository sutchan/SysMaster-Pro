// src/routes.tsx v1.8.167
// 路由表（M-03）：18 条路由占位，与 lib/screens 的 10 个顶级导航屏
// + 子页一一对应（M-15 接线保活路由）。路径数据见 src/nav.ts。
import type { RouteObject } from 'react-router-dom';
import { PATHS } from './nav';
import { MainLayout } from './components/MainLayout';
import { PlaceholderScreen } from './screens/PlaceholderScreen';

/** 18 条路由占位：仅渲染屏名，M-16~M-19 逐屏替换。 */
export const routes: RouteObject[] = [
  {
    path: '/',
    element: <MainLayout />,
    children: [
      { index: true, element: <PlaceholderScreen title="系统概览" path={PATHS.dashboard} /> },
      { path: 'cleaner', element: <PlaceholderScreen title="C 盘瘦身与清理" path={PATHS.cleaner} /> },
      { path: 'cleaner/large-files', element: <PlaceholderScreen title="超大文件透视" path={PATHS.cleanerLargeFiles} /> },
      { path: 'process', element: <PlaceholderScreen title="进程管理" path={PATHS.process} /> },
      { path: 'process/services', element: <PlaceholderScreen title="系统服务" path={PATHS.processServices} /> },
      { path: 'startup', element: <PlaceholderScreen title="启动项管理" path={PATHS.startup} /> },
      { path: 'startup/registry', element: <PlaceholderScreen title="注册表启动源" path={PATHS.startupRegistry} /> },
      { path: 'network', element: <PlaceholderScreen title="网络监控" path={PATHS.network} /> },
      { path: 'network/connections', element: <PlaceholderScreen title="网络连接表" path={PATHS.networkConnections} /> },
      { path: 'network/latency', element: <PlaceholderScreen title="网络延迟测速" path={PATHS.networkLatency} /> },
      { path: 'optimizer', element: <PlaceholderScreen title="系统深度优化" path={PATHS.optimizer} /> },
      { path: 'optimizer/memory', element: <PlaceholderScreen title="内存整理" path={PATHS.optimizerMemory} /> },
      { path: 'optimizer/game-turbo', element: <PlaceholderScreen title="Game Turbo" path={PATHS.optimizerGameTurbo} /> },
      { path: 'logs', element: <PlaceholderScreen title="审计日志" path={PATHS.logs} /> },
      { path: 'logs/archive', element: <PlaceholderScreen title="日志归档" path={PATHS.logsArchive} /> },
      { path: 'tasks', element: <PlaceholderScreen title="定时维护任务" path={PATHS.tasks} /> },
      { path: 'settings', element: <PlaceholderScreen title="系统设置" path={PATHS.settings} /> },
      { path: 'about', element: <PlaceholderScreen title="关于与架构" path={PATHS.about} /> },
    ],
  },
];
