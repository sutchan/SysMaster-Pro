// src/nav.test.ts v1.8.168
// 导航数据契约测试（M-03）：锁定 18 条路由与 10 项顶级导航口径。
import { describe, expect, it } from 'vitest';
import { PATHS, TOP_NAV } from './nav';

describe('nav 数据契约', () => {
  it('共 18 条路由路径', () => {
    expect(Object.keys(PATHS)).toHaveLength(18);
    expect(new Set(Object.values(PATHS)).size).toBe(18);
  });

  it('顶级导航 10 项且路径均在 PATHS 内', () => {
    expect(TOP_NAV).toHaveLength(10);
    const paths = new Set<string>(Object.values(PATHS));
    for (const item of TOP_NAV) {
      expect(paths.has(item.path)).toBe(true);
    }
  });

  it('simple/expert 模式标注与 nav_items 一致', () => {
    const expert = TOP_NAV.filter((i) => i.mode === 'expert').map((i) => i.label);
    expect(expert).toEqual(['进程管理', '网络监控', '审计日志', '定时维护任务']);
  });
});
