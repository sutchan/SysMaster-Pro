// src/routes.tsx v1.8.171
// 路由表（M-15~M-19 逐屏替换占位）：已实现屏接入真实采集，未实现子页保留占位。
import type { RouteObject } from 'react-router-dom';
import { PATHS } from './nav';
import { MainLayout } from './components/MainLayout';
import { PlaceholderScreen } from './screens/PlaceholderScreen';
import { Dashboard } from './screens/Dashboard';
import { Processes } from './screens/Processes';
import { Network } from './screens/Network';
import { Startup } from './screens/Startup';
import { Cleaner } from './screens/Cleaner';
import { Hardware } from './screens/Hardware';

export const routes: RouteObject[] = [
  {
    path: '/',
    element: <MainLayout />,
    children: [
      { index: true, element: <Dashboard /> },
      { path: 'cleaner', element: <Cleaner /> },
      { path: 'cleaner/large-files', element: <Cleaner /> },
      { path: 'process', element: <Processes /> },
      { path: 'process/services', element: <PlaceholderScreen title="系统服务" path={PATHS.processServices} /> },
      { path: 'startup', element: <Startup /> },
      { path: 'startup/registry', element: <Startup /> },
      { path: 'network', element: <Network /> },
      { path: 'network/connections', element: <Network /> },
      { path: 'network/latency', element: <Network /> },
      { path: 'optimizer', element: <PlaceholderScreen title="系统深度优化" path={PATHS.optimizer} /> },
      { path: 'optimizer/memory', element: <PlaceholderScreen title="内存整理" path={PATHS.optimizerMemory} /> },
      { path: 'optimizer/game-turbo', element: <PlaceholderScreen title="Game Turbo" path={PATHS.optimizerGameTurbo} /> },
      { path: 'logs', element: <PlaceholderScreen title="审计日志" path={PATHS.logs} /> },
      { path: 'logs/archive', element: <PlaceholderScreen title="日志归档" path={PATHS.logsArchive} /> },
      { path: 'tasks', element: <PlaceholderScreen title="定时维护任务" path={PATHS.tasks} /> },
      { path: 'settings', element: <PlaceholderScreen title="系统设置" path={PATHS.settings} /> },
      { path: 'about', element: <Hardware /> },
    ],
  },
];
