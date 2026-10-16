// src/components/MainLayout.tsx v1.8.167
// 主壳布局（M-03 占位）：侧栏 + 顶栏 + Outlet；M-15 完成保活路由与快捷键。
import { NavLink, Outlet } from 'react-router-dom';
import { TOP_NAV } from '../nav';

/** 顶部 + 侧栏布局骨架。 */
export function MainLayout() {
  return (
    <div className="app-shell">
      <header className="app-shell__topbar">
        <span className="app-shell__brand">SysMaster-Pro</span>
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
    </div>
  );
}
