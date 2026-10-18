// src/stores/uiMode.test.ts v1.8.175
// 界面模式单测（M-20/M-21）：切换 + 持久化 + 专家路由判定。
import { describe, it, expect, beforeEach } from 'vitest';
import { renderHook, act } from '@testing-library/react';
import { isExpertRoute, setUiMode, toggleUiMode, useUiMode } from './uiMode';

const NAV = [
  { path: '/', mode: 'simple' },
  { path: '/cleaner', mode: 'simple' },
  { path: '/process', mode: 'expert' },
  { path: '/network', mode: 'expert' },
];

beforeEach(() => {
  localStorage.clear();
  setUiMode('simple');
});

describe('useUiMode', () => {
  it('默认 simple；toggle 切到 expert 并持久化', () => {
    const { result } = renderHook(() => useUiMode());
    expect(result.current).toBe('simple');
    act(() => toggleUiMode());
    expect(result.current).toBe('expert');
    expect(localStorage.getItem('sysmaster.uiMode')).toBe('expert');
  });

  it('再次 toggle 回到 simple', () => {
    act(() => {
      toggleUiMode();
      toggleUiMode();
    });
    const { result } = renderHook(() => useUiMode());
    expect(result.current).toBe('simple');
  });
});

describe('isExpertRoute', () => {
  it('识别专家页及其子页', () => {
    expect(isExpertRoute('/process', NAV)).toBe(true);
    expect(isExpertRoute('/network/connections', NAV)).toBe(true);
  });

  it('简单页与根路径不是专家路由', () => {
    expect(isExpertRoute('/', NAV)).toBe(false);
    expect(isExpertRoute('/cleaner', NAV)).toBe(false);
  });
});
