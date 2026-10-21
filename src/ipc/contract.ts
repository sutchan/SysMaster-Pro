// src/ipc/contract.ts v1.8.168
// IPC 契约层（M-04）：invoke 命令面 + event 事件面的 TS 类型定义。
// 约定（rust-migration-plan §13.3）：
// - 命令名 snake_case，与 lib/services/*_io.dart 的采集服务调用面一一映射；
// - 事件名 `domain:event`，用于采样推送与流式进度；
// - PlatformCall<T> 三态**原样透传**，禁止在 IPC 边界退化 Fallback/Failed；
// - 指标缺测 = null ⇒ 前端渲染「未接入」，绝不渲染成 0。
// 双侧手写由 src/ipc/contract.test.ts 契约测试锁定，防静默漂移。

/** 平台调用状态（对齐 lib/services/platform_call_result.dart PlatformCallStatus）。 */
export type PlatformCallStatus = 'ok' | 'fallback' | 'failed';

/**
 * 平台调用三态封装（对齐 PlatformCallResult<T>）。
 * - ok：真实读到数据，value 非空；
 * - fallback：部分字段回退占位，degradedFields **不得为空**；
 * - failed：完全失败，value 为 null，message 为可展示的中文原因。
 */
export interface PlatformCall<T> {
  status: PlatformCallStatus;
  value: T | null;
  message: string;
  degradedFields: string[];
}

/** 断言三态不变量：ok 必有 value、fallback 必有非空退化字段、failed 必无 value。 */
export function assertPlatformCallInvariants<T>(call: PlatformCall<T>): void {
  switch (call.status) {
    case 'ok':
      if (call.value === null) throw new Error('ok 状态必须携带 value');
      if (call.degradedFields.length > 0) throw new Error('ok 状态不得有退化字段');
      break;
    case 'fallback':
      if (call.value === null) throw new Error('fallback 状态必须携带 value');
      if (call.degradedFields.length === 0) throw new Error('fallback 必须指明退化字段名');
      break;
    case 'failed':
      if (call.value !== null) throw new Error('failed 状态不得携带 value');
      if (call.message.length === 0) throw new Error('failed 必须携带可展示原因');
      break;
    default: {
      const never: never = call.status;
      throw new Error(`未知状态: ${String(never)}`);
    }
  }
}

/** invoke 命令面（snake_case，M-06~M-14 实现时逐条接线）。 */
export const INVOKE_COMMANDS = [
  'collect_metrics', // M-06 指标采集
  'list_processes', // M-07 进程表
  'query_process_name', // M-07 PID 实时复核
  'list_connections', // M-07 TCP/UDP 连接
  'list_startup_items', // M-08 启动项四源
  'toggle_startup_item', // M-08 启动项开关
  'clean_junk', // M-09 垃圾清理（回收站软删）
  'trim_memory', // M-10 内存整理
  'list_large_files', // M-11 大文件枚举
  'probe_network_latency', // 网络延迟测速
  'collect_hardware', // M-13 硬件/SMART
  'run_maintenance', // M-14 维护执行器
  'end_process', // M-07 结束进程（受保护进程宿主侧拒绝）
] as const;

export type InvokeCommand = (typeof INVOKE_COMMANDS)[number];

/** event 事件面（`domain:event`，采样推送与流式进度）。 */
export const EVENT_CHANNELS = [
  'metrics:sample', // 指标采样推送
  'clean:progress', // 清理进度
  'largefile:progress', // 大文件枚举流式进度（M-11）
  'system:notify', // 系统通知
] as const;

export type EventChannel = (typeof EVENT_CHANNELS)[number];
