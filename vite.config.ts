// vite.config.ts v1.8.188
// Vite 配置（M-03）：React 插件 + 别名 + vitest 测试环境（M-21 复用）。
import { defineConfig } from 'vitest/config';
import react from '@vitejs/plugin-react';
import { fileURLToPath } from 'node:url';

export default defineConfig({
  plugins: [react()],
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url)),
    },
  },
  // Tauri 关注固定端口，禁用 Vite 自动扩端口
  server: { strictPort: true, port: 5173 },
  build: {
    target: 'es2022',
    outDir: 'dist',
  },
  test: {
    environment: 'jsdom',
    // jsdom 仅在实例 URL 带 origin（http/https）时才提供 window.localStorage；
    // 默认无 origin ⇒ window.localStorage 为 undefined（Node ≥22 的同名实验性全局亦为 undefined），
    // 持久化单测（uiMode 等）必然失败。显式给 origin 修复之。
    environmentOptions: {
      jsdom: { url: 'http://localhost/' },
    },
    globals: true,
    include: ['src/**/*.test.{ts,tsx}'],
    // Node ≥22 实验性 localStorage 全局会遮蔽 jsdom 的，需 setup 覆盖（见 vitest.setup.ts）。
    setupFiles: ['./vitest.setup.ts'],
  },
});
