// src/shortcuts/contract.test.ts v1.8.192
// 快捷键契约扫描（防漂移）：锁定契约完整性，并逐条扫描 handler 源文件确认实现存在。
// 与 src/ipc/contract.test.ts 同思路——契约与实现不得静默漂移。
import { describe, it, expect } from 'vitest';
import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { SHORTCUTS } from './contract';

const here = dirname(fileURLToPath(import.meta.url));

function readHandler(relFromSrc: string): string {
  // handler 相对 src/；本文件在 src/shortcuts/，故上跳一级到 src/。
  return readFileSync(resolve(here, '..', relFromSrc), 'utf8');
}

describe('快捷键契约（SHORTCUTS）', () => {
  it('id 与 combo 均不得重复', () => {
    const ids = SHORTCUTS.map((s) => s.id);
    expect(new Set(ids).size, `重复 id: ${ids.join(',')}`).toBe(ids.length);
    const combos = SHORTCUTS.map((s) => s.combo);
    expect(new Set(combos).size, `重复 combo: ${combos.join(',')}`).toBe(combos.length);
  });

  it('key 非空、modifiers 仅含 ctrl/meta、handler 非空', () => {
    for (const s of SHORTCUTS) {
      expect(s.key.length, `${s.id} key 为空`).toBeGreaterThan(0);
      for (const m of s.modifiers) {
        expect(['ctrl', 'meta'], `${s.id} 非法修饰键 ${m}`).toContain(m);
      }
      expect(s.handler.length, `${s.id} handler 为空`).toBeGreaterThan(0);
    }
  });

  it('每个契约快捷键都在其 handler 源文件中有对应实现（防漂移扫描）', () => {
    for (const s of SHORTCUTS) {
      const src = readHandler(s.handler);
      // 主键字面量须出现在实现里（如 'k' / 'Escape'）。
      const keyLiteral = `'${s.key}'`;
      expect(src, `${s.id}（${s.combo}）的 handler ${s.handler} 未处理键 ${s.key}`).toContain(
        keyLiteral,
      );
      // 若契约声明了修饰键，实现里应出现对应修饰判断（ctrl/meta）。
      if (s.modifiers.length > 0) {
        for (const m of s.modifiers) {
          expect(src, `${s.id} 的 handler 缺少 ${m} 修饰判断`).toContain(m);
        }
      }
    }
  });

  it('如实标注：当前无 Rust/全局快捷键（TS/Rust 等价暂无对照）', () => {
    // 契约为纯前端应用内快捷键；若未来引入 Rust 全局快捷键，应扩展本契约并列登记。
    expect(SHORTCUTS.every((s) => s.handler.startsWith('components/'))).toBe(true);
  });
});
