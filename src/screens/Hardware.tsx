// src/screens/Hardware.tsx v1.8.171
// 关于与架构（M-19）：硬件透视 + S.M.A.R.T；disks/smart 缺口如实标注「未接入」。
import { useEffect } from 'react';
import { useSystemStore } from '../stores/system';
import { fmtGB } from '../utils/format';

export function Hardware() {
  const { hardware, hardwareLoading, hardwareError, loadHardware } = useSystemStore();
  useEffect(() => {
    void loadHardware();
  }, [loadHardware]);

  return (
    <section className="screen" data-testid="screen/about">
      <h1>关于与架构</h1>
      {hardwareError && <p className="screen-error" role="alert">{hardwareError}</p>}
      {hardwareLoading && <p className="screen-note">采集硬件中…</p>}
      {hardware && (
        <div className="metric-grid">
          <MetricCard label="CPU" value={hardware.cpuName || '未接入'} />
          <MetricCard label="物理/逻辑核" value={`${hardware.cpuPhysicalCores}/${hardware.cpuLogicalCores}`} />
          <MetricCard label="内存" value={fmtGB(hardware.ramTotalGB)} />
          <MetricCard label="GPU" value={hardware.gpuName || '未接入'} />
          <MetricCard label="主板" value={hardware.motherboard || '未接入'} />
          <MetricCard label="S.M.A.R.T" value={hardware.smart ? hardware.smart.status : '未接入'} />
        </div>
      )}
      <p className="screen-note">
        架构：Rust（sm-core / sm-sys / sm-elevate / sm-app）+ Tauri 2 + React/TS。原生采集经 windows-rs 在宿主侧执行。
      </p>
    </section>
  );
}

function MetricCard({ label, value }: { label: string; value: string }) {
  return (
    <div className="metric-card">
      <div className="metric-card__label">{label}</div>
      <div className="metric-card__value" title={value}>{value}</div>
    </div>
  );
}
