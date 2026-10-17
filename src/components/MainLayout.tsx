// src/components/MainLayout.tsx v1.8.170
// 主壳布局（M-15）：侧栏 + 顶栏 + Outlet；Ctrl+K 命令面板；键盘/指针活动喂入空闲基准。
import { useEffect, useState } from 'react';
import { NavLink, Outlet } from 'react-router-dom';
import { TOP_NAV } from '../nav';
import { CommandPalette } from './CommandPalette';

export function MainLayout() {
  const [paletteOpen, setPaletteOpen] = useState(false);

  useEffect(() => {
    function onKey(e: KeyboardEvent) {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
        e.preventDefault();
        setPaletteOpen(true);
      } else if (e.key === 'Escape') {
        setPaletteOpen(false);
      }
    }
    // 键盘活动喂入空闲基准（M-14/M-15 红线：纯键盘用户不得被误判空闲而被回收前台工作集）。
    function onActivity() {
      window.dispatchEvent(new CustomEvent('user-activity'));
    }
    window.addEventListener('keydown', onKey);
    window.addEventListener('keydown', onActivity);
    window.addEventListener('pointerdown', onActivity);
    return () => {
      window.removeEventListener('keydown', onKey);
      window.removeEventListener('keydown', onActivity);
      window.removeEventListener('pointerdown', onActivity);
    };
  }, []);

  return (
    <div className="app-shell">
      <header className="app-shell__topbar">
        <span className="app-shell__brand">SysMaster-Pro</span>
        <button
          type="button"
          className="btn"
          onClick={() => setPaletteOpen(true)}
          aria-label="命令面板"
        >
          ⌘K
        </button>
      </header>
      <div className="app-shell__body">
        <nav className="app-shell__sidebar" aria-label="主导航">
          <ul>
            {TOP_NAV.map((item) => (
              <li key={item.path}>
                <NavLink
                  to={item.path}
                  end={item.path === '/'}
                  className={({ isActive }) =>
                    isActive ? 'nav-link nav-link--active' : 'nav-link'
                  }
                >
                  {item.label}
                </NavLink>
              </li>
            ))}
          </ul>
        </nav>
        <main className="app-shell__content">
          <Outlet />
        </main>
      </div>
      {paletteOpen && <CommandPalette onClose={() => setPaletteOpen(false)} />}
    </div>
  );
}
