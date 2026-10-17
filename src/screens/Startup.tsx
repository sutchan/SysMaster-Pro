// src/screens/Startup.tsx v1.8.170
// 启动项管理（M-18）：四源枚举 + 开关写回（注册表备份/服务/文件夹三类）。
import { useEffect } from 'react';
import { useSystemStore } from '../stores/system';

export function Startup() {
  const { startupItems, startupLoading, startupError, loadStartupItems, toggleStartup } =
    useSystemStore();

  useEffect(() => {
    void loadStartupItems();
  }, [loadStartupItems]);

  return (
    <section className="screen" data-testid="screen/startup">
      <h1>启动项管理</h1>
      {startupError && <p className="screen-error" role="alert">{startupError}</p>}
      {startupLoading && <p className="screen-note">枚举中…</p>}
      <table className="data-table">
        <thead>
          <tr>
            <th>名称</th>
            <th>发布者</th>
            <th>来源</th>
            <th>影响</th>
            <th>开机延迟(s)</th>
            <th>启用</th>
          </tr>
        </thead>
        <tbody>
          {startupItems.map((it) => (
            <tr key={it.id}>
              <td>{it.name}</td>
              <td>{it.publisher || '未知'}</td>
              <td>{it.type}</td>
              <td>{it.impact}</td>
              <td>{it.bootDelaySeconds.toFixed(1)}</td>
              <td>
                <label className="switch">
                  <input
                    type="checkbox"
                    checked={it.isEnabled}
                    onChange={(e) => void toggleStartup(it.id, e.target.checked)}
                  />
                  <span>{it.isEnabled ? '开' : '关'}</span>
                </label>
              </td>
            </tr>
          ))}
          {!startupLoading && startupItems.length === 0 && (
            <tr><td colSpan={6} className="screen-note">未接入</td></tr>
          )}
        </tbody>
      </table>
    </section>
  );
}
