// src/ipc/contract.test.ts v1.8.173
// IPC 三态契约不变量单测（M-04/M-21）：锁定 ok/fallback/failed 的约束，防边界静默退化。
import { describe, it, expect } from 'vitest';
import { assertPlatformCallInvariants, INVOKE_COMMANDS, EVENT_CHANNELS } from './contract';
import type { PlatformCall } from './contract';

function call<T>(c: PlatformCall<T>): PlatformCall<T> {
  return c;
}

describe('assertPlatformCallInvariants', () => {
  it('ok：必须携带 value 且无退化字段', () => {
    expect(() =>
      assertPlatformCallInvariants(call<number>({ status: 'ok', value: 5, message: '', degradedFields: [] })),
    ).not.toThrow();
  });

  it('ok 缺 value 抛错', () => {
    expect(() =>
      assertPlatformCallInvariants(call<number>({ status: 'ok', value: null, message: '', degradedFields: [] })),
    ).toThrow();
  });

  it('ok 携带退化字段抛错', () => {
    expect(() =>
      assertPlatformCallInvariants(call<number>({ status: 'ok', value: 5, message: '', degradedFields: ['cpu'] })),
    ).toThrow();
  });

  it('fallback：必须携带 value 且非空退化字段', () => {
    expect(() =>
      assertPlatformCallInvariants(
        call<number>({ status: 'fallback', value: 5, message: '部分缺测', degradedFields: ['cpu'] }),
      ),
    ).not.toThrow();
  });

  it('fallback 退化字段为空抛错', () => {
    expect(() =>
      assertPlatformCallInvariants(call<number>({ status: 'fallback', value: 5, message: 'x', degradedFields: [] })),
    ).toThrow();
  });

  it('failed：value 必须为 null 且 message 非空', () => {
    expect(() =>
      assertPlatformCallInvariants(
        call<number>({ status: 'failed', value: null, message: '宿主 IPC 未就绪', degradedFields: [] }),
      ),
    ).not.toThrow();
  });

  it('failed 携带 value 抛错', () => {
    expect(() =>
      assertPlatformCallInvariants(
        call<number>({ status: 'failed', value: 5, message: 'x', degradedFields: [] }),
      ),
    ).toThrow();
  });

  it('failed 缺 message 抛错', () => {
    expect(() =>
      assertPlatformCallInvariants(call<number>({ status: 'failed', value: null, message: '', degradedFields: [] })),
    ).toThrow();
  });
});

describe('command / event surface', () => {
  it('固定 13 个 invoke 命令', () => {
    expect(INVOKE_COMMANDS.length).toBe(13);
  });

  it('固定 4 个事件通道', () => {
    expect(EVENT_CHANNELS.length).toBe(4);
  });
});
