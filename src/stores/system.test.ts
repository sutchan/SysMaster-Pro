// src/stores/system.test.ts v1.8.178
// 系统存储集成单测（M-21）：经注入的假 invoke 驱动 store 动作，
// 验证三态如实落 state、缺测/失败不造数（红线）。
import { describe, it, expect, beforeEach } from 'vitest';
import { renderHook, act } from '@testing-library/react';
import { setInvoke } from '../ipc/client';
import { useSystemStore, __resetSystemStoreForTest } from './system';
import type { PlatformCall } from '../ipc/contract';

type InvokeFn = Parameters<typeof setInvoke>[0];

function ok<T>(value: T): PlatformCall<T> {
  return { status: 'ok', value, message: '', degradedFields: [] };
}
function failed<T>(message: string): PlatformCall<T> {
  return { status: 'failed', value: null, message, degradedFields: [] };
}

const fakeMetric = {
  cpuPercent: 12.5,
  cpuTemp: null,
  cpuFreqGHz: 3.4,
  cpuCoreUsages: [10, 20, 30],
  ramUsedGB: 8,
  ramTotalGB: 16,
  gpuPercent: null,
  gpuTemp: null,
  vramUsedGB: null,
  vramTotalGB: null,
  diskUsedGB: 100,
  diskTotalGB: 256,
  netDownloadMBs: 1.2,
  netUploadMBs: 0.3,
  pingMs: null,
  healthScore: 88,
};

beforeEach(() => {
  __resetSystemStoreForTest();
});

describe('useSystemStore', () => {
  it('loadMetrics：宿主 ok 时写入 metric、清 error', async () => {
    const invoke = ((cmd: string) =>
      cmd === 'collect_metrics'
        ? Promise.resolve(ok(fakeMetric))
        : Promise.resolve(failed('unexpected'))) as unknown as InvokeFn;
    setInvoke(invoke);

    const { result } = renderHook(() => useSystemStore());
    await act(async () => {
      await result.current.loadMetrics();
    });
    expect(result.current.metric).toEqual(fakeMetric);
    expect(result.current.metricError).toBeNull();
    expect(result.current.metricLoading).toBe(false);
  });

  it('loadMetrics：宿主 failed 时如实记错、metric 保持 null（不造数）', async () => {
    setInvoke((() => Promise.resolve(failed('宿主 IPC 未就绪'))) as unknown as InvokeFn);
    const { result } = renderHook(() => useSystemStore());
    await act(async () => {
      await result.current.loadMetrics();
    });
    expect(result.current.metric).toBeNull();
    expect(result.current.metricError).toBe('宿主 IPC 未就绪');
  });

  it('loadProcesses：CollectList.ok=false 时记 message 且不伪造成数据', async () => {
    const invoke = ((cmd: string) =>
      cmd === 'list_processes'
        ? Promise.resolve(ok({ items: [], ok: false, message: '进程枚举失败' }))
        : Promise.resolve(failed('unexpected'))) as unknown as InvokeFn;
    setInvoke(invoke);
    const { result } = renderHook(() => useSystemStore());
    await act(async () => {
      await result.current.loadProcesses();
    });
    expect(result.current.processes).toEqual([]);
    expect(result.current.processesError).toBe('进程枚举失败');
  });

  it('endProcess：复核 PID 归属后调用宿主 end_process，如实透传结果（不谎报）', async () => {
    // v1.8.188（M-07 接入）：end_process 命令已真实接入；受保护进程由宿主拒绝（ok:false），
    // 前端透传真实结果并附带 PID 归属上下文，绝不伪造「已提交/已结束」。
    const invoke = ((cmd: string) => {
      if (cmd === 'query_process_name') return Promise.resolve(ok({ pid: 4242, name: 'svchost.exe' }));
      if (cmd === 'end_process')
        return Promise.resolve(ok({ pid: 4242, ok: false, message: '受保护进程，已拒绝终止' }));
      return Promise.resolve(failed('unexpected'));
    }) as unknown as InvokeFn;
    setInvoke(invoke);
    const { result } = renderHook(() => useSystemStore());
    let out: { ok: boolean; message: string } | undefined;
    await act(async () => {
      out = await result.current.endProcess(4242);
    });
    expect(out?.ok).toBe(false); // 受保护进程被拒
    expect(out?.message).toContain('受保护');
    expect(out?.message).toContain('svchost.exe'); // 附带 PID 归属上下文
  });

  it('endProcess：宿主 failed 时如实透传失败原因', async () => {
    setInvoke((() => Promise.resolve(failed('宿主 IPC 未就绪'))) as unknown as InvokeFn);
    const { result } = renderHook(() => useSystemStore());
    let out: { ok: boolean; message: string } | undefined;
    await act(async () => {
      out = await result.current.endProcess(1);
    });
    expect(out?.ok).toBe(false);
    expect(out?.message).toBe('宿主 IPC 未就绪');
  });
});
