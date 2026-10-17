// src/screens/Network.tsx v1.8.170
// 网络监控（M-18）：连接表 + 延迟测速（独立传参，不经 shell 拼接）。
import { useEffect, useState } from 'react';
import { useSystemStore } from '../stores/system';

export function Network() {
  const { connections, connectionsLoading, connectionsError, loadConnections } =
    useSystemStore();
  const [target, setTarget] = useState('127.0.0.1');
  const [ping, setPing] = useState<{ pingMs: number | null; message: string } | null>(null);
  const [pinging, setPinging] = useState(false);

  useEffect(() => {
    void loadConnections();
  }, [loadConnections]);

  async function onProbe() {
    setPinging(true);
    setPing(null);
    try {
      const r = await (await import('../ipc/api')).probeNetworkLatency(target);
      setPing({ pingMs: r.value?.pingMs ?? null, message: r.message });
    } finally {
      setPinging(false);
    }
  }

  return (
    <section className="screen" data-testid="screen/network">
      <h1>网络监控</h1>
      {connectionsError && <p className="screen-error" role="alert">{connectionsError}</p>}
      {connectionsLoading && <p className="screen-note">枚举中…</p>}
      <table className="data-table">
        <thead>
          <tr>
            <th>协议</th>
            <th>本地</th>
            <th>远端</th>
            <th>状态</th>
            <th>进程</th>
            <th>PID</th>
          </tr>
        </thead>
        <tbody>
          {connections.map((c, i) => (
            <tr key={`${c.protocol}-${c.localAddress}-${c.remoteAddress}-${i}`}>
              <td>{c.protocol}</td>
              <td>{c.localAddress}</td>
              <td>{c.remoteAddress}</td>
              <td>{c.state}</td>
              <td>{c.processName}</td>
              <td>{c.pid}</td>
            </tr>
          ))}
          {!connectionsLoading && connections.length === 0 && (
            <tr><td colSpan={6} className="screen-note">未接入</td></tr>
          )}
        </tbody>
      </table>

      <h2>延迟测速</h2>
      <div className="row">
        <input className="input" value={target} onChange={(e) => setTarget(e.target.value)} aria-label="探测目标" />
        <button type="button" className="btn" onClick={onProbe} disabled={pinging}>
          {pinging ? '探测中…' : '测速'}
        </button>
      </div>
      {ping && (
        <p className="screen-note">
          {ping.pingMs != null ? `延迟 ${ping.pingMs} ms` : ping.message}
        </p>
      )}
    </section>
  );
}
