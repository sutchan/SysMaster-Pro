// src/components/CommandPalette.tsx v1.8.170
// 命令面板（M-15）：Ctrl+K 唤起，过滤导航项；契约四件套迁移见 rust-migration-plan §13。
import { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { TOP_NAV } from '../nav';

export function CommandPalette({ onClose }: { onClose: () => void }) {
  const navigate = useNavigate();
  const [q, setQ] = useState('');
  const items = useMemo(
    () => TOP_NAV.filter((i) => i.label.includes(q.trim())),
    [q],
  );

  return (
    <div
      className="palette-overlay"
      onClick={onClose}
      data-testid="command-palette"
    >
      <div className="palette" onClick={(e) => e.stopPropagation()}>
        <input
          autoFocus
          className="input"
          placeholder="输入命令…"
          value={q}
          onChange={(e) => setQ(e.target.value)}
          aria-label="命令面板输入"
        />
        <ul className="palette__list">
          {items.map((i) => (
            <li key={i.path}>
              <button
                type="button"
                className="palette__item"
                onClick={() => {
                  navigate(i.path);
                  onClose();
                }}
              >
                {i.label}
              </button>
            </li>
          ))}
          {items.length === 0 && <li className="screen-note">无匹配命令</li>}
        </ul>
      </div>
    </div>
  );
}
