// src/ipc/client.ts v1.8.168
// Tauri invoke/event 封装（M-04）：统一入口，保留三态透传语义。
// 浏览器环境（无宿主注入）降级为**显式失败/抛错**，绝不伪造默认值。
//
// ⚠️ v1.8.168 修复（第 11 轮审查 I-1「死开关」第 7 形态）：
// 旧 `subscribeEvent` 对「宿主未注入」与「宿主已注入」两条路径**返回同一个
// 空函数**，且从不调用 `handler` ⇒ 调用方以为订阅成功，实际永远收不到事件，
// 也不会有任何报错——典型的「死开关」（界面/接口像是通了，实际不存在）。
// 现改为：宿主未就绪**抛错**（调用方必须显式处理），并新增真实订阅入口
// `setEventBinder`，让 M-02 之后的接线有落点且可被单测覆盖。
import type { EventChannel, InvokeCommand, PlatformCall } from './contract';
import { assertPlatformCallInvariants } from './contract';

/** Tauri invoke 的最小签名（避免骨架期依赖 @tauri-apps/api）。 */
type InvokeFn = <T>(cmd: string, args?: Record<string, unknown>) => Promise<T>;

/** 事件取消订阅函数。 */
type UnlistenFn = () => void;

/** 事件绑定器：由宿主注入（对齐 `@tauri-apps/api` 的 `listen`）。 */
export type EventBinder = (channel: string, handler: (payload: unknown) => void) => Promise<UnlistenFn>;

/** 注入点：M-02 宿主就绪后由 main.tsx 注入 Tauri 的 invoke / listen。 */
let invokeImpl: InvokeFn | null = null;
let eventBinder: EventBinder | null = null;

/** 注入 invoke 实现（宿主装配点）。 */
export function setInvoke(fn: InvokeFn): void {
  invokeImpl = fn;
}

/** 注入事件绑定实现（宿主装配点，M-02 接线时调用）。 */
export function setEventBinder(binder: EventBinder): void {
  eventBinder = binder;
}

/** 重置注入状态（仅供测试隔离使用）。 */
export function resetHostInjection(): void {
  invokeImpl = null;
  eventBinder = null;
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

/**
 * 订阅事件通道，返回取消订阅函数（卸载时必须调用，对齐 dispose 取消订阅）。
 *
 * ⚠️ 宿主未就绪时**抛错**而非静默返回空函数：静默 no-op 会让调用方
 * 误以为订阅成功，实则永远收不到事件（第 11 轮审查「死开关」）。
 * 事件是**推送**语义，没有三态可返回，只能用异常显式表达失败。
 */
export async function subscribeEvent(
  channel: EventChannel,
  handler: (payload: unknown) => void,
): Promise<UnlistenFn> {
  if (!eventBinder) {
    throw new Error(
      `无法订阅事件通道「${channel}」：宿主事件桥未就绪（请先调用 setEventBinder）`,
    );
  }
  return eventBinder(channel, handler);
}
