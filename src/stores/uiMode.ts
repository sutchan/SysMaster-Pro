// src/stores/uiMode.ts v1.8.175
// 界面模式（M-20）：简单/专家切换 + localStorage 持久化 + 专家路由判定。零依赖外部 store。
import { useSyncExternalStore } from 'react';

export type UiMode = 'simple' | 'expert';

const STORAGE_KEY = 'sysmaster.uiMode';

function readInitial(): UiMode {
  try {
    const v = localStorage.getItem(STORAGE_KEY);
    if (v === 'simple' || v === 'expert') return v;
  } catch {
    // 无 localStorage（SSR / 隐私模式）：默认简单模式。
  }
  return 'simple';
}

let mode: UiMode = readInitial();
const listeners = new Set<() => void>();

function commit(next: UiMode): void {
  if (next === mode) return;
  mode = next;
  try {
    localStorage.setItem(STORAGE_KEY, next);
  } catch {
    // 持久化失败不阻断切换本身。
  }
  listeners.forEach((l) => l());
}

function subscribe(l: () => void): () => void {
  listeners.add(l);
  return () => {
    listeners.delete(l);
  };
}

function getSnapshot(): UiMode {
  return mode;
}

/** 订阅当前界面模式。 */
export function useUiMode(): UiMode {
  return useSyncExternalStore(subscribe, getSnapshot, getSnapshot);
}

/** 设置界面模式（持久化）。 */
export function setUiMode(next: UiMode): void {
  commit(next);
}

/** 在简单/专家间切换（持久化）。 */
export function toggleUiMode(): void {
  commit(mode === 'simple' ? 'expert' : 'simple');
}

/** 判定路径是否为「专家专属」路由（含其子页），供简单模式自动回退仪表盘。 */
export function isExpertRoute(
  path: string,
  nav: ReadonlyArray<{ path: string; mode: string }>,
): boolean {
  return nav.some(
    (i) => i.mode === 'expert' && (path === i.path || path.startsWith(`${i.path}/`)),
  );
}
