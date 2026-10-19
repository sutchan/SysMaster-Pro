// src/stores/system/store.ts v1.8.185
// 系统存储核心（从 system.ts 拆分，200 行门禁）：基于 React `useSyncExternalStore`
// 的零依赖外部存储。动作集见 ./actions.ts，类型与初始数据见 ./types.ts。
// 说明：不引入 zustand —— 新增依赖须同步进 package-lock，否则 CI `npm ci` 失败；
// 这里用 React 内置原语实现同款「useSystemStore()」API，避免未锁定依赖。
import { useSyncExternalStore } from 'react';
import { resetHostInjection } from '../../ipc/client';
import { createActions } from './actions';
import { initialData, type SystemState } from './types';

const listeners = new Set<() => void>();

function setState(partial: Partial<SystemState>): void {
  snapshot = { ...snapshot, ...partial };
  listeners.forEach((l) => l());
}

function getSnapshot(): SystemState {
  return snapshot;
}

let snapshot: SystemState = { ...initialData, ...createActions({ setState, getSnapshot }) };

function subscribe(l: () => void): () => void {
  listeners.add(l);
  return () => {
    listeners.delete(l);
  };
}

/** 订阅系统状态（返回完整 state，含动作）。任一 setState 触发重渲染。 */
export function useSystemStore(): SystemState {
  return useSyncExternalStore(subscribe, getSnapshot, getSnapshot);
}

/** 测试隔离：重置 store 数据与宿主注入（仅供 vitest）。 */
export function __resetSystemStoreForTest(): void {
  resetHostInjection();
  setState(initialData);
}
