// src/ipc/contract.test.ts v1.8.167
// IPC 契约测试（M-04）：锁定三态不变量与命令/事件命名口径，防双侧漂移。
import { describe, expect, it } from 'vitest';
import {
  EVENT_CHANNELS,
  INVOKE_COMMANDS,
  assertPlatformCallInvariants,
  type PlatformCall,
} from './contract';
import { invokePlatform } from './client';

describe('PlatformCall 三态不变量', () => {
  it('ok 状态携带 value 且无退化字段', () => {
    const ok: PlatformCall<number> = {
      status: 'ok', value: 42, message: '采集成功', degradedFields: [],
    };
    expect(() => assertPlatformCallInvariants(ok)).not.toThrow();
  });

  it('fallback 必须指明非空退化字段', () => {
    const bad: PlatformCall<number> = {
      status: 'fallback', value: 0, message: '部分回退', degradedFields: [],
    };
    expect(() => assertPlatformCallInvariants(bad)).toThrow('退化字段');
  });

  it('failed 必须携带可展示原因且无 value', () => {
    const bad: PlatformCall<number> = {
      status: 'failed', value: 1, message: '', degradedFields: [],
    };
    expect(() => assertPlatformCallInvariants(bad)).toThrow();
  });

  it('缺测指标为 null 而非 0（如实语义）', () => {
    const missing: PlatformCall<{ cpuUsage: number | null }> = {
      status: 'ok', value: { cpuUsage: null }, message: 'ok', degradedFields: [],
    };
    expect(missing.value?.cpuUsage).toBeNull();
    expect(missing.value?.cpuUsage).not.toBe(0);
  });
});

describe('命令面与事件面命名', () => {
  it('命令名全部 snake_case', () => {
    for (const cmd of INVOKE_COMMANDS) {
      expect(cmd).toMatch(/^[a-z][a-z0-9_]*$/);
    }
    expect(INVOKE_COMMANDS).toHaveLength(12);
  });

  it('事件名全部为 domain:event 形式', () => {
    for (const ch of EVENT_CHANNELS) {
      expect(ch).toMatch(/^[a-z][a-z0-9]*:[a-z][a-z0-9]*$/);
    }
    expect(EVENT_CHANNELS).toHaveLength(4);
  });
});

describe('invokePlatform 宿主未注入', () => {
  it('如实返回 failed，不伪造默认值', async () => {
    const r = await invokePlatform<number>('collect_metrics');
    expect(r.status).toBe('failed');
    expect(r.value).toBeNull();
    expect(r.message).toContain('未就绪');
  });
});
