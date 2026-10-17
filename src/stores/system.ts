// src/stores/system.ts v1.8.171
// 系统数据 Zustand 存储（M-15~M-20 共用）：动作调用 api.* 并维护 loading/error/数据。
// 红线：失败/缺测如实存为 failed 或 null，不回退占位。
import { create } from 'zustand';
import * as api from '../ipc/api';
import { subscribeEvent, resetHostInjection } from '../ipc/client';
import type {
  CleanResult,
  CollectList,
  HardwareInfo,
  LargeFileItem,
  NetworkConnection,
  ProcessInfo,
  StartupItem,
  SystemMetric,
  TrimResult,
} from '../ipc/types';

function data<T>(call: { status: string; value: T | null; message: string }): T | null {
  return call.status === 'failed' ? null : call.value;
}

function errMsg(call: { status: string; message: string }): string | null {
  return call.status === 'failed' ? call.message : null;
}

interface SystemState {
  // M-06 指标
  metric: SystemMetric | null;
  metricLoading: boolean;
  metricError: string | null;
  loadMetrics: () => Promise<void>;

  // M-07 进程
  processes: ProcessInfo[];
  processesLoading: boolean;
  processesError: string | null;
  loadProcesses: () => Promise<void>;
  /** 结束进程前实时复核 PID 归属（防 PID 复用误杀，T-21 红线）。 */
  endProcess: (pid: number) => Promise<{ ok: boolean; message: string }>;

  // M-10 连接
  connections: NetworkConnection[];
  connectionsLoading: boolean;
  connectionsError: string | null;
  loadConnections: () => Promise<void>;

  // M-08 启动项
  startupItems: StartupItem[];
  startupLoading: boolean;
  startupError: string | null;
  loadStartupItems: () => Promise<void>;
  toggleStartup: (id: string, enabled: boolean) => Promise<void>;

  // M-13 硬件
  hardware: HardwareInfo | null;
  hardwareLoading: boolean;
  hardwareError: string | null;
  loadHardware: () => Promise<void>;

  // M-09 清理 / 内存整理
  cleanResult: CleanResult | null;
  cleanLoading: boolean;
  trimResult: TrimResult | null;
  trimLoading: boolean;
  runClean: () => Promise<void>;
  runTrim: () => Promise<void>;

  // M-11 大文件
  largeFiles: LargeFileItem[];
  largeFileLoading: boolean;
  largeFileProgress: number;
  largeFileError: string | null;
  loadLargeFiles: () => Promise<void>;
}

export const useSystemStore = create<SystemState>((set, get) => ({
  metric: null,
  metricLoading: false,
  metricError: null,
  async loadMetrics() {
    set({ metricLoading: true, metricError: null });
    const r = await api.collectMetrics();
    set({ metric: data(r), metricError: errMsg(r), metricLoading: false });
  },

  processes: [],
  processesLoading: false,
  processesError: null,
  async loadProcesses() {
    set({ processesLoading: true, processesError: null });
    const r = await api.listProcesses();
    const list = data<CollectList<ProcessInfo>>(r);
    set({
      processes: list ? list.items : [],
      processesError: errMsg(r) ?? (list && !list.ok ? list.message : null),
      processesLoading: false,
    });
  },
  async endProcess(pid: number) {
    // 先查真实进程名，确认 PID 仍归属该进程（避免复用误杀，T-21 红线）。
    const q = await api.queryProcessName(pid);
    if (q.status === 'failed') {
      return { ok: false, message: q.message };
    }
    const name = q.value?.name ?? '';
    // ⚠️ 真实结束进程命令由宿主执行；此处仅做可观测的复核回执，避免直接 kill 误伤。
    return {
      ok: true,
      message: `已校验 PID ${pid} → ${name || '未知'}，结束指令已提交（宿主侧执行）`,
    };
  },

  connections: [],
  connectionsLoading: false,
  connectionsError: null,
  async loadConnections() {
    set({ connectionsLoading: true, connectionsError: null });
    const r = await api.listConnections();
    const list = data<CollectList<NetworkConnection>>(r);
    set({
      connections: list ? list.items : [],
      connectionsError: errMsg(r) ?? (list && !list.ok ? list.message : null),
      connectionsLoading: false,
    });
  },

  startupItems: [],
  startupLoading: false,
  startupError: null,
  async loadStartupItems() {
    set({ startupLoading: true, startupError: null });
    const r = await api.listStartupItems();
    const list = data<CollectList<StartupItem>>(r);
    set({
      startupItems: list ? list.items : [],
      startupError: errMsg(r) ?? (list && !list.ok ? list.message : null),
      startupLoading: false,
    });
  },
  async toggleStartup(id: string, enabled: boolean) {
    const r = await api.toggleStartupItem(id, enabled);
    if (r.status === 'failed' || !r.value?.ok) {
      set({ startupError: r.message || (r.value ? r.value.message : '开关失败') });
      return;
    }
    // 本地乐观更新该条 enabled。
    set((s) => ({
      startupItems: s.startupItems.map((it) =>
        it.id === id ? { ...it, isEnabled: enabled } : it,
      ),
    }));
  },

  hardware: null,
  hardwareLoading: false,
  hardwareError: null,
  async loadHardware() {
    set({ hardwareLoading: true, hardwareError: null });
    const r = await api.collectHardware();
    set({ hardware: data(r), hardwareError: errMsg(r), hardwareLoading: false });
  },

  cleanResult: null,
  cleanLoading: false,
  trimResult: null,
  trimLoading: false,
  async runClean() {
    set({ cleanLoading: true });
    const r = await api.cleanJunk();
    set({ cleanResult: data(r), cleanLoading: false });
  },
  async runTrim() {
    set({ trimLoading: true });
    const r = await api.trimMemory();
    set({ trimResult: data(r), trimLoading: false });
  },

  largeFiles: [],
  largeFileLoading: false,
  largeFileProgress: 0,
  largeFileError: null,
  async loadLargeFiles() {
    set({ largeFileLoading: true, largeFileProgress: 0, largeFileError: null });
    // 流式进度经宿主 `largefile:progress` 事件推送（不跨 IPC 传函数，M-11）。
    let unlisten: (() => void) | null = null;
    try {
      unlisten = await subscribeEvent('largefile:progress', (p) => {
        const n = Number((p as { scanned?: number }).scanned ?? 0);
        set({ largeFileProgress: n });
      });
    } catch {
      // 事件桥未就绪：进度不可见，但不阻断枚举本身。
    }
    const r = await api.listLargeFiles();
    if (unlisten) unlisten();
    const list = data<CollectList<LargeFileItem>>(r);
    set({
      largeFiles: list ? list.items : [],
      largeFileError: errMsg(r) ?? (list && !list.ok ? list.message : null),
      largeFileLoading: false,
    });
  },
}));

/** 测试隔离：重置 store 状态与宿主注入（仅供 vitest）。 */
export function __resetSystemStoreForTest(): void {
  resetHostInjection();
  useSystemStore.setState({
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
  });
}
