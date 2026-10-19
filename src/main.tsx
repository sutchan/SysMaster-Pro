// src/main.tsx v1.8.184
// 前端入口：安装宿主桥接后挂载 Router 与主题提供者（M-03/M-04 接线）。
import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { RouterProvider } from 'react-router-dom';
import { router } from './router';
import { ThemeProvider } from './theme/ThemeProvider';
import { installHostBridge } from './ipc/host';

async function boot() {
  // v1.8.184（typecheck 修复）：`#root` 查找与判空移入 boot 内——函数声明会被提升，
  // const 窄化不穿透提升的函数体，原先在模块顶部 guard 后 `container` 仍是
  // `HTMLElement | null`，传给 `createRoot` 报 TS2345。移入后窄化在函数内直接生效。
  const container = document.getElementById('root');
  if (!container) {
    throw new Error('缺少 #root 挂载点');
  }
  await installHostBridge();
  createRoot(container).render(
    <StrictMode>
      <ThemeProvider>
        <RouterProvider router={router} />
      </ThemeProvider>
    </StrictMode>,
  );
}

void boot();
