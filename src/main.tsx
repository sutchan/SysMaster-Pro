// src/main.tsx v1.8.170
// 前端入口：安装宿主桥接后挂载 Router 与主题提供者（M-03/M-04 接线）。
import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { RouterProvider } from 'react-router-dom';
import { router } from './router';
import { ThemeProvider } from './theme/ThemeProvider';
import { installHostBridge } from './ipc/host';

const container = document.getElementById('root');
if (!container) {
  throw new Error('缺少 #root 挂载点');
}

async function boot() {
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
