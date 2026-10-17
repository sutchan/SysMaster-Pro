// vite.config.ts v1.8.168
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
    globals: true,
    include: ['src/**/*.test.{ts,tsx}'],
  },
});
