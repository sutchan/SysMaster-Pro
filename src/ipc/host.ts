// src/ipc/host.ts v1.8.171
// 宿主桥接（M-02/M-04 接线点）：在 Tauri 运行时注入 invoke/listen 到 client。
// 浏览器环境（dev/preview）注入失败 → 捕获并保留「未就绪」，invokePlatform 如实返回 failed。
import { setInvoke, setEventBinder } from './client';

export async function installHostBridge(): Promise<void> {
  try {
    const core = await import('@tauri-apps/api/core');
    setInvoke((cmd: string, args?: Record<string, unknown>) => core.invoke(cmd, args));
    const ev = await import('@tauri-apps/api/event');
    setEventBinder((channel: string, handler: (payload: unknown) => void) =>
      ev.listen(channel, (e) => handler((e as { payload: unknown }).payload)),
    );
  } catch {
    // 非 Tauri 宿主：保持未注入，IPC 调用如实降级为 failed，绝不伪造数据。
  }
}
