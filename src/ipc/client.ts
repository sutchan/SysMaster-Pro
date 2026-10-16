// src/ipc/client.ts v1.8.167
// Tauri invoke/event 封装（M-04）：统一入口，保留三态透传语义。
// 浏览器环境（无 @tauri-apps/api）降级为显式失败，**不**伪造默认值。
import type { EventChannel, InvokeCommand, PlatformCall } from './contract';
import { assertPlatformCallInvariants } from './contract';

/** Tauri invoke 的最小签名（避免骨架期依赖 @tauri-apps/api）。 */
type InvokeFn = <T>(cmd: string, args?: Record<string, unknown>) => Promise<T>;

/** 注入点：M-02 宿主就绪后由 main.tsx 注入 Tauri 的 invoke。 */
let invokeImpl: InvokeFn | null = null;

/** 注入 invoke 实现（宿主装配点）。 */
export function setInvoke(fn: InvokeFn): void {
  invokeImpl = fn;
}

/** 是否已注入宿主 invoke（浏览器环境为 false）。 */
export function isHostReady(): boolean {
  return invokeImpl !== null;
}

/**
 * 执行平台调用并**校验三态不变量**后返回。
 * 失败时不 catch 成默认值——原样抛出或返回 failed（第 7 轮教训）。
 */
export async function invokePlatform<T>(
  cmd: InvokeCommand,
  args?: Record<string, unknown>,
): Promise<PlatformCall<T>> {
  if (!invokeImpl) {
    // 宿主未注入：如实返回 failed，禁止降级为占位数据。
    return {
      status: 'failed',
      value: null,
      message: '宿主 IPC 未就绪（浏览器环境无 Tauri 宿主）',
      degradedFields: [],
    };
  }
  const result = await invokeImpl<PlatformCall<T>>(cmd, args);
  assertPlatformCallInvariants(result);
  return result;
}

/** 订阅事件通道，返回取消订阅函数（卸载时必须调用，对齐 dispose 取消订阅）。 */
export function subscribeEvent(
  channel: EventChannel,
  handler: (payload: unknown) => void,
): () => void {
  if (!invokeImpl) {
    return () => undefined;
  }
  // M-02 宿主就绪后接入 @tauri-apps/api event；此处仅保留契约占位。
  void channel;
  void handler;
  return () => undefined;
}
