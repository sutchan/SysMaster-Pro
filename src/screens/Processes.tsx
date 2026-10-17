// src/screens/Processes.tsx v1.8.170
// 进程管理（M-18）：进程表 + 结束进程（先 queryProcessName 复核 PID 归属，防复用误杀）。
import { useEffect, useState } from 'react';
import { useSystemStore } from '../stores/system';
import { fmtPercent, fmtMB } from '../utils/format';

export function Processes() {
  const { processes, processesLoading, processesError, loadProcesses, endProcess } =
    useSystemStore();
  const [feedback, setFeedback] = useState<string | null>(null);

  useEffect(() => {
    void loadProcesses();
  }, [loadProcesses]);

  return (
    <section className="screen" data-testid="screen/process">
      <h1>进程管理</h1>
      {processesError && <p className="screen-error" role="alert">{processesError}</p>}
      {processesLoading && <p className="screen-note">枚举中…</p>}
      {feedback && <p className="screen-note">{feedback}</p>}
      <table className="data-table">
        <thead>
          <tr>
            <th>PID</th>
            <th>名称</th>
            <th>CPU%</th>
            <th>工作集</th>
            <th>属性</th>
            <th>操作</th>
          </tr>
        </thead>
        <tbody>
          {processes.map((p) => (
            <tr key={p.pid}>
              <td>{p.pid}</td>
              <td>{p.name}</td>
              <td>{fmtPercent(p.cpuPercent)}</td>
              <td>{fmtMB(p.workingSetMb)}</td>
              <td>{p.isSystem ? <span className="badge badge--danger">系统/受保护</span> : <span className="badge">用户</span>}</td>
              <td>
                <button
                  type="button"
                  className="btn"
                  onClick={async () => {
                    const r = await endProcess(p.pid);
                    setFeedback(r.message);
                  }}
                >
                  结束
                </button>
              </td>
            </tr>
          ))}
          {!processesLoading && processes.length === 0 && (
            <tr><td colSpan={6} className="screen-note">未接入</td></tr>
          )}
        </tbody>
      </table>
    </section>
  );
}
