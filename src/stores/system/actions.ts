// src/stores/system/actions.ts v1.8.185
// 系统存储动作集（从 system.ts 拆分，200 行门禁）。
// 动作调用 api.* 并维护 loading/error/数据；失败/缺测如实存为 failed 或 null，不回退占位。
// 经 createActions 依赖注入 setState/getSnapshot，避免与 store 核心循环依赖。
import * as api from '../../ipc/api';
import { subscribeEvent } from '../../ipc/client';
import type {
  CollectList,
  LargeFileItem,
  NetworkConnection,
  ProcessInfo,
  StartupItem,
} from '../../ipc/types';
import type { SystemState } from './types';

export interface ActionDeps {
  setState: (partial: Partial<SystemState>) => void;
  getSnapshot: () => SystemState;
}

function data<T>(call: { status: string; value: T | null; message: string }): T | null {
  return call.status === 'failed' ? null : call.value;
}

function errMsg(call: { status: string; message: string }): string | null {
  return call.status === 'failed' ? call.message : null;
}

export function createActions(deps: ActionDeps) {
  const { setState, getSnapshot } = deps;
  return {
    async loadMetrics() {
      setState({ metricLoading: true, metricError: null });
      const r = await api.collectMetrics();
      setState({ metric: data(r), metricError: errMsg(r), metricLoading: false });
    },
    async loadProcesses() {
      setState({ processesLoading: true, processesError: null });
      const r = await api.listProcesses();
      const list = data<CollectList<ProcessInfo>>(r);
      setState({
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
      // ⚠️ v1.8.178（第 22 轮审查 S-1「虚假成功提示」第 8 形态）：
      // 旧实现无条件返回 `ok:true` + 「结束指令已提交（宿主侧执行）」，但 IPC
      // 命令面**根本没有结束进程命令**（INVOKE_COMMANDS 12 条中无 end_process），
      // 即：无论点什么，界面永远显示「已提交」，而系统上什么都没发生。
      // 现改为**如实说明能力未接入**，不谎报成功（对齐 Unlocker/Game Turbo 的既有口径）。
      return {
        ok: false,
        message: `已校验 PID ${pid} → ${name || '未知'}，但结束进程能力尚未接入宿主（无 end_process 命令），未执行任何终止操作`,
      };
    },
    async loadConnections() {
      setState({ connectionsLoading: true, connectionsError: null });
      const r = await api.listConnections();
      const list = data<CollectList<NetworkConnection>>(r);
      setState({
        connections: list ? list.items : [],
        connectionsError: errMsg(r) ?? (list && !list.ok ? list.message : null),
        connectionsLoading: false,
      });
    },
    async loadStartupItems() {
      setState({ startupLoading: true, startupError: null });
      const r = await api.listStartupItems();
      const list = data<CollectList<StartupItem>>(r);
      setState({
        startupItems: list ? list.items : [],
        startupError: errMsg(r) ?? (list && !list.ok ? list.message : null),
        startupLoading: false,
      });
    },
    async toggleStartup(id: string, enabled: boolean) {
      const r = await api.toggleStartupItem(id, enabled);
      if (r.status === 'failed' || !r.value?.ok) {
        setState({ startupError: r.message || (r.value ? r.value.message : '开关失败') });
        return;
      }
      // 本地乐观更新该条 enabled。
      setState({
        startupItems: getSnapshot().startupItems.map((it) =>
          it.id === id ? { ...it, isEnabled: enabled } : it,
        ),
      });
    },
    async loadHardware() {
      setState({ hardwareLoading: true, hardwareError: null });
      const r = await api.collectHardware();
      setState({ hardware: data(r), hardwareError: errMsg(r), hardwareLoading: false });
    },
    async runClean() {
      setState({ cleanLoading: true });
      const r = await api.cleanJunk();
      setState({ cleanResult: data(r), cleanLoading: false });
    },
    async runTrim() {
      setState({ trimLoading: true });
      const r = await api.trimMemory();
      setState({ trimResult: data(r), trimLoading: false });
    },
    async loadLargeFiles() {
      setState({ largeFileLoading: true, largeFileProgress: 0, largeFileError: null });
      // 流式进度经宿主 `largefile:progress` 事件推送（不跨 IPC 传函数，M-11）。
      let unlisten: (() => void) | null = null;
      try {
        unlisten = await subscribeEvent('largefile:progress', (p) => {
          const n = Number((p as { scanned?: number }).scanned ?? 0);
          setState({ largeFileProgress: n });
        });
      } catch {
        // 事件桥未就绪：进度不可见，但不阻断枚举本身。
      }
      const r = await api.listLargeFiles();
      if (unlisten) unlisten();
      const list = data<CollectList<LargeFileItem>>(r);
      setState({
        largeFiles: list ? list.items : [],
        largeFileError: errMsg(r) ?? (list && !list.ok ? list.message : null),
        largeFileLoading: false,
      });
    },
  };
}

export type SystemActions = ReturnType<typeof createActions>;
