// src/components/CommandPalette.test.tsx v1.8.174
// 命令面板组件测试（M-21）：渲染全部导航项 + 关键字过滤 + 无匹配提示。
import { describe, it, expect, vi } from 'vitest';
import { render, screen, fireEvent } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { CommandPalette } from './CommandPalette';

function setup() {
  const onClose = vi.fn();
  render(
    <MemoryRouter>
      <CommandPalette onClose={onClose} />
    </MemoryRouter>,
  );
  return { onClose };
}

describe('CommandPalette', () => {
  it('默认渲染顶级导航项', () => {
    setup();
    expect(screen.getByText('系统概览')).toBeTruthy();
    expect(screen.getByText('进程管理')).toBeTruthy();
    expect(screen.getByText('关于与架构')).toBeTruthy();
  });

  it('按 label 关键字过滤', () => {
    setup();
    fireEvent.change(screen.getByLabelText('命令面板输入'), { target: { value: '进程' } });
    expect(screen.queryByText('系统概览')).toBeNull();
    expect(screen.getByText('进程管理')).toBeTruthy();
  });

  it('无匹配时给出提示', () => {
    setup();
    fireEvent.change(screen.getByLabelText('命令面板输入'), {
      target: { value: 'zzz-不存在' },
    });
    expect(screen.getByText('无匹配命令')).toBeTruthy();
  });

  it('点击导航项后关闭面板', () => {
    const { onClose } = setup();
    fireEvent.click(screen.getByText('网络监控'));
    expect(onClose).toHaveBeenCalledTimes(1);
  });
});
