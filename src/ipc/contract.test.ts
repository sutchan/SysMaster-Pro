// src/ipc/contract.test.ts v1.8.169
// IPC 契约测试（M-04）：锁定三态不变量与命令/事件命名口径，防双侧漂移。
//
// ⚠️ v1.8.169 新增「死开关」回归断言（第 11 轮审查 I-1）：
// 旧 `subscribeEvent` 在宿主未就绪时静默返回空函数，调用方无从得知
// 订阅失败——本组用例要求「必须 reject」并验证注入后**真的能收到事件**。
import { afterEach, describe, expect, it, vi } from 'vitest';
import {
  EVENT_CHANNELS,
  INVOKE_COMMANDS,
  assertPlatformCallInvariants,
  type PlatformCall,
} from './contract';
import {
  invokePlatform,
  isHostReady,
  resetHostInjection,
  setEventBinder,
  setInvoke,
  subscribeEvent,
} from './client';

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
  afterEach(() => {
    resetHostInjection();
  });

  it('如实返回 failed，不伪造默认值', async () => {
    const r = await invokePlatform<number>('collect_metrics');
    expect(r.status).toBe('failed');
    expect(r.value).toBeNull();
    expect(r.message).toContain('未就绪');
  });

  it('isHostReady 如实反映注入状态', () => {
    expect(isHostReady()).toBe(false);
    setInvoke(async () => ({}) as never);
    expect(isHostReady()).toBe(true);
  });

  it('宿主返回的三态被原样透传，不被退化成默认值', async () => {
    // 红线：IPC 边界禁止把 fallback/failed 退化为 ok + 0。
    setInvoke(async () => ({
      status: 'fallback',
      value: { cpuUsage: null },
      message: '',
      degradedFields: ['disk'],
    }) as never);
    const r = await invokePlatform<{ cpuUsage: number | null }>('collect_metrics');
    expect(r.status).toBe('fallback');
    expect(r.degradedFields).toEqual(['disk']);
    expect(r.value?.cpuUsage).toBeNull();
  });

  it('宿主返回违反不变量的载荷时抛错，而非静默接受', async () => {
    // ok 却无 value ⇒ 必须在边界暴露，不能流到 UI 变成「空数据」。
    setInvoke(async () => ({
      status: 'ok',
      value: null,
      message: '',
      degradedFields: [],
    }) as never);
    await expect(invokePlatform<number>('collect_metrics')).rejects.toThrow('value');
  });
});

// ============================================================================
// v1.8.169 · I-1 回归：subscribeEvent 不得是「死开关」
// ============================================================================

describe('subscribeEvent 宿主未注入', () => {
  afterEach(() => {
    resetHostInjection();
  });

  it('必须 reject，不得静默返回 no-op', async () => {
    // 旧实现返回 `() => undefined`，调用方以为订阅成功却永远收不到事件。
    await expect(
      subscribeEvent('metrics:sample', () => undefined),
    ).rejects.toThrow('事件桥未就绪');
  });
});

describe('subscribeEvent 宿主已注入', () => {
  afterEach(() => {
    resetHostInjection();
  });

  it('注入后事件真的能送达 handler，并可取消订阅', async () => {
    const handlers = new Map<string, (p: unknown) => void>();
    const unlisten = vi.fn();
    setEventBinder(async (channel, handler) => {
      handlers.set(channel, handler);
      // 取消订阅须移除 handler（模拟宿主真实退订）；否则「取消后不得再投递」断言失效
      return () => {
        handlers.delete(channel);
        unlisten();
      };
    });

    const received: unknown[] = [];
    const off = await subscribeEvent('metrics:sample', (p) => received.push(p));

    // 模拟宿主推送
    handlers.get('metrics:sample')?.({ cpuUsage: 12 });
    expect(received).toEqual([{ cpuUsage: 12 }]);

    off();
    expect(unlisten).toHaveBeenCalledTimes(1);

    // 取消后不得再投递
    handlers.get('metrics:sample')?.({ cpuUsage: 99 });
    expect(received).toHaveLength(1);
  });
});
