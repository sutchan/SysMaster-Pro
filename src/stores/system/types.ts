// src/stores/system/types.ts v1.8.185
// 系统存储类型与初始数据（从 system.ts 拆分，200 行门禁）。
// 状态字段口径见 system.ts：失败/缺测如实存 failed 或 null，不回退占位。
import type {
  CleanResult,
  HardwareInfo,
  LargeFileItem,
  NetworkConnection,
  ProcessInfo,
  StartupItem,
  SystemMetric,
  TrimResult,
} from '../../ipc/types';

export interface SystemState {
  metric: SystemMetric | null;
  metricLoading: boolean;
  metricError: string | null;
  processes: ProcessInfo[];
  processesLoading: boolean;
  processesError: string | null;
  connections: NetworkConnection[];
  connectionsLoading: boolean;
  connectionsError: string | null;
  startupItems: StartupItem[];
  startupLoading: boolean;
  startupError: string | null;
  hardware: HardwareInfo | null;
  hardwareLoading: boolean;
  hardwareError: string | null;
  cleanResult: CleanResult | null;
  cleanLoading: boolean;
  trimResult: TrimResult | null;
  trimLoading: boolean;
  largeFiles: LargeFileItem[];
  largeFileLoading: boolean;
  largeFileProgress: number;
  largeFileError: string | null;
  loadMetrics: () => Promise<void>;
  loadProcesses: () => Promise<void>;
  endProcess: (pid: number) => Promise<{ ok: boolean; message: string }>;
  loadConnections: () => Promise<void>;
  loadStartupItems: () => Promise<void>;
  toggleStartup: (id: string, enabled: boolean) => Promise<void>;
  loadHardware: () => Promise<void>;
  runClean: () => Promise<void>;
  runTrim: () => Promise<void>;
  loadLargeFiles: () => Promise<void>;
}

export const initialData = {
  metric: null,
  metricLoading: false,
  metricError: null,
  processes: [],
  processesLoading: false,
  processesError: null,
  connections: [],
  connectionsLoading: false,
  connectionsError: null,
  startupItems: [],
  startupLoading: false,
  startupError: null,
  hardware: null,
  hardwareLoading: false,
  hardwareError: null,
  cleanResult: null,
  cleanLoading: false,
  trimResult: null,
  trimLoading: false,
  largeFiles: [],
  largeFileLoading: false,
  largeFileProgress: 0,
  largeFileError: null,
};
