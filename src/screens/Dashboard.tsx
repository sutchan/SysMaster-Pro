// src/screens/Dashboard.tsx v1.8.171
// 仪表盘（M-16）：核心指标卡 + 逐核瀑布 + 健康分；缺测渲染「未接入」，不编 0。
import { useEffect } from 'react';
import { useSystemStore } from '../stores/system';
import { fmtGB, fmtPercent, fmtGHz, fmtCores } from '../utils/format';

export function Dashboard() {
  const { metric, metricLoading, metricError, loadMetrics } = useSystemStore();
  useEffect(() => {
    void loadMetrics();
  }, [loadMetrics]);

  return (
    <section className="screen" data-testid="screen/">
      <h1>系统概览</h1>
      {metricError && <p className="screen-error" role="alert">{metricError}</p>}
      {metricLoading && <p className="screen-note">采集中…</p>}
      {metric && (
        <>
          <div className="metric-grid">
            <MetricCard label="CPU 占用" value={fmtPercent(metric.cpuPercent)} />
            <MetricCard label="CPU 频率" value={fmtGHz(metric.cpuFreqGHz)} />
            <MetricCard label="内存已用" value={fmtGB(metric.ramUsedGB)} sub={fmtGB(metric.ramTotalGB)} />
            <MetricCard label="磁盘已用" value={fmtGB(metric.diskUsedGB)} sub={fmtGB(metric.diskTotalGB)} />
            <MetricCard label="下行" value={fmtPercent(null)} custom={metric.netDownloadMBs != null ? `${metric.netDownloadMBs.toFixed(1)} MB/s` : '未接入'} />
            <MetricCard label="上行" value={fmtPercent(null)} custom={metric.netUploadMBs != null ? `${metric.netUploadMBs.toFixed(1)} MB/s` : '未接入'} />
            <MetricCard label="健康分" value={metric.healthScore != null ? String(metric.healthScore) : '未接入'} />
          </div>
          <h2>逐核负载（{fmtCores(metric.cpuCoreUsages)}）</h2>
          <div className="core-bars">
            {metric.cpuCoreUsages.length === 0 && <p className="screen-note">未接入</p>}
            {metric.cpuCoreUsages.map((u, i) => (
              <div className="core-bar" key={i} title={`核 ${i + 1}: ${u.toFixed(1)}%`}>
                <div className="core-bar__fill" style={{ height: `${Math.min(100, Math.max(0, u))}%` }} />
                <span className="core-bar__label">{i + 1}</span>
              </div>
            ))}
          </div>
        </>
      )}
    </section>
  );
}

function MetricCard({
  label,
  value,
  sub,
  custom,
}: {
  label: string;
  value: string;
  sub?: string;
  custom?: string;
}) {
  return (
    <div className="metric-card">
      <div className="metric-card__label">{label}</div>
      <div className="metric-card__value">{custom ?? value}</div>
      {sub && <div className="metric-card__sub">{sub}</div>}
    </div>
  );
}
