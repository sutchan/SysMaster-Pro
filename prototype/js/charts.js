/* ============================================================
   SysMaster-Pro 原型 — 图表渲染 (Chart.js)
   path: prototype/js/charts.js  v1.8.13
   按屏幕懒加载渲染各 Chart.js 实例，仅渲染一次
   ============================================================ */
'use strict';

const CHART_RENDERED = {};

function renderChartsFor(name) {
  if (name === 'dashboard' && !CHART_RENDERED.dashboard) {
    CHART_RENDERED.dashboard = true;
    const ctx1 = document.getElementById('dashboardLineChart');
    if (ctx1) window.__dashChart = new Chart(ctx1, {
      type: 'line',
      data: {
        labels: Array.from({ length: 20 }, (_, i) => (10 - i * 0.5).toFixed(1) + 'm'),
        datasets: [
          { label: 'CPU %', data: Array.from({ length: 20 }, () => 20 + Math.random() * 60), borderColor: 'hsl(var(--primary))', backgroundColor: 'hsl(var(--primary)/.15)', tension: .35, fill: true, borderWidth: 2, pointRadius: 0 },
          { label: 'Memory %', data: Array.from({ length: 20 }, () => 60 + Math.random() * 30), borderColor: 'hsl(var(--warning))', backgroundColor: 'hsl(var(--warning)/.12)', tension: .35, fill: true, borderWidth: 2, pointRadius: 0 },
        ],
      },
      options: {
        responsive: true, maintainAspectRatio: false,
        plugins: { legend: { position: 'bottom', labels: { usePointStyle: true, boxWidth: 8, font: { size: 11 } } } },
        scales: {
          x: { grid: { display: false }, ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } } },
          y: { beginAtZero: true, max: 100, ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } }, grid: { color: 'hsl(var(--border))', drawBorder: false } },
        },
      },
    });
  }
  if (name === 'memory' && !CHART_RENDERED.memory) {
    CHART_RENDERED.memory = true;
    const ctx = document.getElementById('memoryLineChart');
    if (ctx) new Chart(ctx, {
      type: 'line',
      data: { labels: Array.from({ length: 24 }, (_, i) => i + ':00'), datasets: [{ label: '已使用 (MB)', data: Array.from({ length: 24 }, (_, i) => 18000 + Math.sin(i / 2) * 1800 + Math.random() * 800), borderColor: 'hsl(var(--primary))', backgroundColor: 'hsl(var(--primary)/.15)', fill: true, tension: .35, borderWidth: 2, pointRadius: 0 }] },
      options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { x: { grid: { display: false }, ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } } }, y: { ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } }, grid: { color: 'hsl(var(--border))' } } } },
    });
  }
  if (name === 'disk' && !CHART_RENDERED.disk) {
    CHART_RENDERED.disk = true;
    const ctx = document.getElementById('diskDoughnut');
    if (ctx) new Chart(ctx, {
      type: 'doughnut',
      data: {
        labels: ['系统', '应用程序', '用户数据', '缓存', '其他', '可用'],
        datasets: [{ data: [38, 20, 16, 10, 4, 12], borderWidth: 0, backgroundColor: ['hsl(var(--primary))', 'hsl(var(--info))', 'hsl(var(--warning))', 'hsl(var(--success))', 'hsl(var(--muted-foreground))', 'hsl(var(--muted))'] }],
      },
      options: {
        responsive: true, maintainAspectRatio: false, cutout: '65%',
        plugins: { legend: { position: 'right', labels: { usePointStyle: true, boxWidth: 10, font: { size: 11 } } } },
      },
    });
  }
  if (name === 'monitoring' && !CHART_RENDERED.monitoring) {
    CHART_RENDERED.monitoring = true;
    const c1 = document.getElementById('ioBarChart');
    if (c1) new Chart(c1, {
      type: 'bar',
      data: {
        labels: Array.from({ length: 12 }, (_, i) => (10 - i).toFixed(0) + 'm'),
        datasets: [
          { label: '读取 (MB/s)', data: Array.from({ length: 12 }, () => 2 + Math.random() * 30), backgroundColor: 'hsl(var(--primary))' },
          { label: '写入 (MB/s)', data: Array.from({ length: 12 }, () => 1 + Math.random() * 20), backgroundColor: 'hsl(var(--brand-2))' },
        ],
      },
      options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'bottom', labels: { boxWidth: 10, usePointStyle: true, font: { size: 11 } } } }, scales: { x: { grid: { display: false }, ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } } }, y: { ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } }, grid: { color: 'hsl(var(--border))' } } } },
    });
    const c2 = document.getElementById('monitoringAreaChart');
    if (c2) new Chart(c2, {
      type: 'line',
      data: {
        labels: Array.from({ length: 30 }, (_, i) => (30 - i).toFixed(0)),
        datasets: [
          { label: 'CPU', data: Array.from({ length: 30 }, () => 30 + Math.random() * 50), borderColor: 'hsl(var(--primary))', backgroundColor: 'hsl(var(--primary)/.12)', fill: true, tension: .35, borderWidth: 2, pointRadius: 0 },
          { label: '内存', data: Array.from({ length: 30 }, () => 60 + Math.random() * 25), borderColor: 'hsl(var(--warning))', backgroundColor: 'hsl(var(--warning)/.10)', fill: true, tension: .35, borderWidth: 2, pointRadius: 0 },
          { label: '磁盘', data: Array.from({ length: 30 }, () => 10 + Math.random() * 40), borderColor: 'hsl(var(--info))', backgroundColor: 'hsl(var(--info)/.10)', fill: true, tension: .35, borderWidth: 2, pointRadius: 0 },
        ],
      },
      options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'bottom', labels: { usePointStyle: true, boxWidth: 10, font: { size: 11 } } } }, scales: { x: { grid: { display: false }, ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 }, maxTicksLimit: 10 } }, y: { ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } }, grid: { color: 'hsl(var(--border))' } } } },
    });
  }
  if (name === 'network' && !CHART_RENDERED.network) {
    CHART_RENDERED.network = true;
    const c = document.getElementById('netLineChart');
    if (c) new Chart(c, {
      type: 'line',
      data: {
        labels: Array.from({ length: 40 }, (_, i) => i),
        datasets: [
          { label: '下载 (KB/s)', data: Array.from({ length: 40 }, () => 200 + Math.random() * 800), borderColor: 'hsl(var(--primary))', backgroundColor: 'hsl(var(--primary)/.15)', fill: true, tension: .35, borderWidth: 2, pointRadius: 0 },
          { label: '上传 (KB/s)', data: Array.from({ length: 40 }, () => 40 + Math.random() * 300), borderColor: 'hsl(var(--brand-2))', backgroundColor: 'hsl(var(--brand-2)/.15)', fill: true, tension: .35, borderWidth: 2, pointRadius: 0 },
        ],
      },
      options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'bottom', labels: { usePointStyle: true, boxWidth: 10, font: { size: 11 } } } }, scales: { x: { display: false }, y: { ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } }, grid: { color: 'hsl(var(--border))' } } } },
    });
  }
}
