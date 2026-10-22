// src/ipc/api.ts v1.8.171
// 12 个采集/维护命令的类型化封装（M-06~M-14 接线）。全部经 client.invokePlatform 透传三态。
// 红线：不得把失败/缺测退化成默认值；参数独立传入，绝不拼接命令（M-12 安全契约）。
import { invokePlatform } from './client';
import type { InvokeCommand } from './contract';
import type { CommandName, CommandResult, InvokeResultMap } from './types';

/** 类型安全的命令调用：命令名与返回类型由 InvokeResultMap 锁死。 */
export async function callCommand<K extends CommandName>(
  cmd: K,
  args?: Record<string, unknown>,
): Promise<CommandResult<K>> {
  return invokePlatform<InvokeResultMap[K]>(cmd as InvokeCommand, args);
}

/** M-06 指标采集。 */
export const collectMetrics = () => callCommand('collect_metrics');
/** M-07 进程表。 */
export const listProcesses = () => callCommand('list_processes');
/** M-07 PID→进程名实时复核（结束进程前必调，防 PID 复用误杀）。 */
export const queryProcessName = (pid: number) => callCommand('query_process_name', { pid });
/** M-07 结束进程（受保护进程在宿主侧拒绝，防误杀）。 */
export const endProcess = (pid: number, expectedName?: string) =>
  callCommand('end_process', { pid, expected_name: expectedName });
/** M-10 TCP/UDP 连接表。 */
export const listConnections = () => callCommand('list_connections');
/** M-08 自启项四源枚举。 */
export const listStartupItems = () => callCommand('list_startup_items');
/** M-08 自启项开关。 */
export const toggleStartupItem = (id: string, enabled: boolean) =>
  callCommand('toggle_startup_item', { id, enabled });
/** M-09 垃圾清理（回收站软删）。 */
export const cleanJunk = () => callCommand('clean_junk');
/** M-09 内存整理（EmptyWorkingSet）。 */
export const trimMemory = () => callCommand('trim_memory');
/** M-11 大文件枚举（流式进度经 `largefile:progress` 事件推送，不跨 IPC 传函数）。 */
export const listLargeFiles = () => callCommand('list_large_files');
/** M-06/M-10 网络延迟测速。目标独立传参，不经 shell 拼接。 */
export const probeNetworkLatency = (target: string) =>
  callCommand('probe_network_latency', { target });
/** M-13 硬件透视 + S.M.A.R.T。 */
export const collectHardware = () => callCommand('collect_hardware');
/** M-14 维护执行器（clean_junk / trim_memory）。 */
export const runMaintenance = (action: string) => callCommand('run_maintenance', { action });
