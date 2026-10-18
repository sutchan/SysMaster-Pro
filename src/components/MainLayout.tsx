// src/components/MainLayout.tsx v1.8.175
// 主壳布局（M-15/M-20）：侧栏 + 顶栏 + Outlet；Ctrl+K 命令面板；键盘活动喂空闲基准；
// 简单/专家界面模式（M-20）：按模式过滤导航 + 顶栏切换 + 简单模式访问专家页自动回仪表盘。
import { useEffect, useState } from 'react';
import { NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom';
import { TOP_NAV } from '../nav';
import { CommandPalette } from './CommandPalette';
import { isExpertRoute, toggleUiMode, useUiMode } from '../stores/uiMode';

export function MainLayout() {
  const [paletteOpen, setPaletteOpen] = useState(false);
  const mode = useUiMode();
  const location = useLocation();
  const navigate = useNavigate();

  // M-20：简单模式下访问专家专属页（含子页）→ 自动回仪表盘（replace，不留历史）。
  useEffect(() => {
    if (mode === 'simple' && isExpertRoute(location.pathname, TOP_NAV)) {
      navigate('/', { replace: true });
    }
  }, [mode, location.pathname, navigate]);

  // Ctrl+K 命令面板 + 键盘/指针活动喂入空闲基准（M-14/M-15 红线）。
  useEffect(() => {
    function onKey(e: KeyboardEvent) {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
        e.preventDefault();
        setPaletteOpen(true);
      } else if (e.key === 'Escape') {
        setPaletteOpen(false);
      }
    }
    // 纯键盘用户不得被误判空闲（键盘活动喂空闲基准）。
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

  // 简单模式仅展示 simple 项；专家模式展示全部。
  const items = mode === 'expert' ? TOP_NAV : TOP_NAV.filter((i) => i.mode === 'simple');

  return (
    <div className="app-shell">
      <header className="app-shell__topbar">
        <span className="app-shell__brand">SysMaster-Pro</span>
        <div className="row">
          <button
            type="button"
            className="btn"
            id="uiModeToggle"
            onClick={() => toggleUiMode()}
          >
            {mode === 'simple' ? '切换到专家模式' : '切换到简单模式'}
          </button>
          <button
            type="button"
            className="btn"
            onClick={() => setPaletteOpen(true)}
            aria-label="命令面板"
          >
            ⌘K
          </button>
        </div>
      </header>
      <div className="app-shell__body">
        <nav className="app-shell__sidebar" aria-label="主导航">
          <ul>
            {items.map((item) => (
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
