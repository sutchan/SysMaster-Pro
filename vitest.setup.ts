// vitest.setup.ts v1.8.188
// 测试启动 setup：保证 jsdom 环境下 `localStorage` 可用（含 Node ≥22 全局遮蔽的修正）。
//
// 背景（2026-10-21 第 30 轮本机 node 26 + vitest 4 + jsdom 25 实测）：
// 1) vitest 的 jsdom 环境虽把 `environment:'jsdom'` 且 `url` 设为 http://localhost/，
//    但 `window.localStorage` 的 getter **返回 undefined**（jsdom 未提供可用 Storage）；
// 2) Node ≥22.4 自带实验性 `localStorage` 全局（未传 `--localstorage-file` 时为
//    undefined 的 getter），会进一步遮蔽。
// 二者叠加令 `src/stores/uiMode` 等持久化单测的 `localStorage.clear()` 抛
// 「Cannot read properties of undefined」（源码侧调用被 try/catch 吞掉、静默不持久化，
// 断言同样失败）——本机实跑 7 文件 35 用例中 4 例全红即此因。
//
// 修法：jsdom 未提供可用 localStorage 时，注入等价的内存 Storage（仅作用于测试进程），
// 并同步覆盖 globalThis.localStorage 以消除 Node 同名全局的遮蔽。不影响生产构建
// （Tauri WebView 有真实 localStorage；本文件仅被 vitest setupFiles 引用）。
function createMemoryStorage(): Storage {
  const store = new Map<string, string>();
  return {
    get length() {
      return store.size;
    },
    clear() {
      store.clear();
    },
    getItem(key: string) {
      const v = store.get(key);
      return v === undefined ? null : v;
    },
    key(index: number) {
      const keys = [...store.keys()];
      return index >= 0 && index < keys.length ? keys[index] : null;
    },
    removeItem(key: string) {
      store.delete(key);
    },
    setItem(key: string, value: string) {
      store.set(key, String(value));
    },
  };
}

if (typeof window !== 'undefined') {
  const w = window as unknown as { localStorage?: Storage };
  if (!w.localStorage || typeof w.localStorage.getItem !== 'function') {
    Object.defineProperty(w, 'localStorage', {
      value: createMemoryStorage(),
      configurable: true,
      writable: true,
    });
  }
  // 覆盖 Node 的同名实验性全局（其 descriptor 为 getter、可配置，实测可覆盖）。
  Object.defineProperty(globalThis, 'localStorage', {
    value: w.localStorage,
    configurable: true,
    writable: true,
  });
}
