// src/ipc/types.ts v1.8.171
// 与 crates/sm-core/src/models.rs 一一对齐（camelCase 序列化字段名，GB/MB/GHz 保留大写）。
// 红线：数值字段 `null` = 本次未测得，UI 必须渲染「未接入」，禁止以 0 兜底。
import type { PlatformCall } from './contract';

/** 实时系统指标快照（M-06）。全部数值可空。 */
export interface SystemMetric {
  cpuPercent: number | null;
  cpuTemp: number | null;
  cpuFreqGHz: number | null;
  /** 逐核心负载，长度以实测逻辑核数为准。 */
  cpuCoreUsages: number[];
  ramUsedGB: number | null;
  ramTotalGB: number | null;
  gpuPercent: number | null;
  gpuTemp: number | null;
  vramUsedGB: number | null;
  vramTotalGB: number | null;
  diskUsedGB: number | null;
  diskTotalGB: number | null;
  netDownloadMBs: number | null;
  netUploadMBs: number | null;
  pingMs: number | null;
  healthScore: number | null;
}

/** 采集列表「如实」三态容器（M-04 契约）。 */
export interface CollectList<T> {
  items: T[];
  ok: boolean;
  message: string;
}

/** 进程条目（M-07）。 */
export interface ProcessInfo {
  pid: number;
  name: string;
  /** 实时 CPU 占用百分比，未测得为 null。 */
  cpuPercent: number | null;
  /** 工作集（MB），未测得为 null。 */
  workingSetMb: number | null;
  /** 是否系统/受保护进程（结束操作需白名单保护）。 */
  isSystem: boolean;
}

/** PID → 进程名实时复核（M-07）。 */
export interface ProcessNameQuery {
  pid: number;
  name: string;
}

/** 结束进程结果（M-07）。受保护/非法 PID 以 ok:false 如实回报。 */
export interface ProcessTerminateResult {
  pid: number;
  ok: boolean;
  message: string;
}

/** 活动网络连接（M-10）。 */
export interface NetworkConnection {
  protocol: string;
  localAddress: string;
  remoteAddress: string;
  state: string;
  processName: string;
  pid: number;
}

/** 开机自启项（M-08）。 */
export interface StartupItem {
  id: string;
  name: string;
  publisher: string;
  path: string;
  /** 来源类型：注册表/服务/计划任务。 */
  type: string;
  /** 开机影响等级：高/中/低。 */
  impact: string;
  bootDelaySeconds: number;
  isEnabled: boolean;
}

/** 自启项开关结果（M-08）。 */
export interface StartupToggleResult {
  id: string;
  enabled: boolean;
  ok: boolean;
  message: string;
}

/** 大文件条目（>1GB，M-11）。 */
export interface LargeFileItem {
  name: string;
  path: string;
  sizeGB: number;
  category: string;
  lastModified: string;
  isSelected: boolean;
}

/** 磁盘健康（M-13，未接入为 null）。 */
export interface DiskHealth {
  lifeLeftPercent: number | null;
  temperatureC: number | null;
  status: string;
}

/** 单块磁盘信息（M-13）。 */
export interface DiskInfo {
  model: string;
  mount: string;
  totalGB: number;
  usedGB: number;
  health: DiskHealth | null;
}

/** 整机 S.M.A.R.T 汇总（M-13，未接入为 null）。 */
export interface SmartInfo {
  nvmeHealthPercent: number | null;
  temperatureC: number | null;
  status: string;
}

/** 硬件透视（M-13）。 */
export interface HardwareInfo {
  cpuName: string;
  cpuPhysicalCores: number;
  cpuLogicalCores: number;
  ramTotalGB: number;
  gpuName: string;
  motherboard: string;
  disks: DiskInfo[];
  smart: SmartInfo | null;
}

/** 内存整理结果（M-09）。 */
export interface TrimResult {
  trimmedCount: number;
  failedCount: number;
  freedMb: number;
  message: string;
}

/** 垃圾清理结果（M-09，回收站软删）。 */
export interface CleanResult {
  fileCount: number;
  cleanedBytes: number;
  categories: string[];
  message: string;
}

/** 网络延迟测速结果（M-06/M-10）。 */
export interface LatencyResult {
  target: string;
  pingMs: number | null;
  message: string;
}

/** 维护动作结果（M-14）。 */
export interface MaintenanceResult {
  action: string;
  ok: boolean;
  detail: string;
  freedRamGB: number;
  freedDiskGB: number;
}

/** 13 个命令 → 返回值类型的映射（单一真源，api.ts 复用）。 */
export interface InvokeResultMap {
  collect_metrics: SystemMetric;
  list_processes: CollectList<ProcessInfo>;
  query_process_name: ProcessNameQuery;
  list_connections: CollectList<NetworkConnection>;
  list_startup_items: CollectList<StartupItem>;
  toggle_startup_item: StartupToggleResult;
  clean_junk: CleanResult;
  trim_memory: TrimResult;
  list_large_files: CollectList<LargeFileItem>;
  probe_network_latency: LatencyResult;
  collect_hardware: HardwareInfo;
  run_maintenance: MaintenanceResult;
  end_process: ProcessTerminateResult;
}

export type CommandName = keyof InvokeResultMap;

/** 命令返回结果的便捷别名。 */
export type CommandResult<K extends CommandName> = PlatformCall<InvokeResultMap[K]>;
