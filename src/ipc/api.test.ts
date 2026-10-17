// src/ipc/api.test.ts v1.8.170
// 命令封装（M-21 移植）：callCommand 把命令名与返回类型锁死，并透传三态不变量。
import { describe, it, expect, vi, beforeEach } from 'vitest';
import * as client from './client';
import { callCommand } from './api';

vi.mock('./client', async (importOriginal) => {
  const actual = await importOriginal<typeof client>();
  return { ...actual, invokePlatform: vi.fn() };
});

import { invokePlatform } from './client';

const mockInvoke = invokePlatform as unknown as ReturnType<typeof vi.fn>;

beforeEach(() => {
  mockInvoke.mockReset();
});

const OK = { status: 'ok', value: { cpuPercent: 5 }, message: '', degradedFields: [] } as const;

describe('callCommand', () => {
  it('把命令名映射到类型化 invoke 并返回 PlatformCall', async () => {
    mockInvoke.mockResolvedValue(OK);
    const r = await callCommand('collect_metrics');
    expect(mockInvoke).toHaveBeenCalledWith('collect_metrics', undefined);
    expect(r.status).toBe('ok');
  });

  it('透传参数（PID 复核等），不拼接命令', async () => {
    mockInvoke.mockResolvedValue({
      status: 'ok',
      value: { pid: 999, name: 'svchost.exe' },
      message: '',
      degradedFields: [],
    });
    await callCommand('query_process_name', { pid: 999 });
    expect(mockInvoke).toHaveBeenCalledWith('query_process_name', { pid: 999 });
  });

  it('failed 状态原样返回，不退化成默认值', async () => {
    mockInvoke.mockResolvedValue({
      status: 'failed',
      value: null,
      message: '宿主 IPC 未就绪',
      degradedFields: [],
    });
    const r = await callCommand('list_processes');
    expect(r.status).toBe('failed');
    expect(r.value).toBeNull();
    expect(r.message).toBe('宿主 IPC 未就绪');
  });
});
