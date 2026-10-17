// src/utils/format.test.ts v1.8.171
// 格式化工具（M-21 移植）：缺测 null ⇒ 「未接入」，不编 0（T-19/T-21 红线）。
import { describe, it, expect } from 'vitest';
import { fmtGB, fmtPercent, fmtMB, fmtGHz, fmtCores, fmtBytes } from './format';

describe('format', () => {
  it('fmtGB：缺测渲染未接入', () => {
    expect(fmtGB(null)).toBe('未接入');
    expect(fmtGB(undefined)).toBe('未接入');
    expect(fmtGB(1.5)).toBe('1.50 GB');
  });

  it('fmtPercent：缺测渲染未接入', () => {
    expect(fmtPercent(null)).toBe('未接入');
    expect(fmtPercent(50.0)).toBe('50.0%');
  });

  it('fmtMB：缺测渲染未接入', () => {
    expect(fmtMB(null)).toBe('未接入');
    expect(fmtMB(256)).toBe('256 MB');
  });

  it('fmtGHz：缺测渲染未接入', () => {
    expect(fmtGHz(null)).toBe('未接入');
    expect(fmtGHz(3.4)).toBe('3.40 GHz');
  });

  it('fmtCores：空数组渲染未接入', () => {
    expect(fmtCores([])).toBe('未接入');
    expect(fmtCores(undefined)).toBe('未接入');
    expect(fmtCores([1, 2, 3])).toBe('3 核');
  });

  it('fmtBytes：按量级换算', () => {
    expect(fmtBytes(null)).toBe('未接入');
    expect(fmtBytes(0)).toBe('0 B');
    expect(fmtBytes(2_000_000_000)).toBe('2.00 GB');
  });
});
