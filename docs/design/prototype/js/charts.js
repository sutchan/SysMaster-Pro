/* ============================================================
   SysMaster-Pro 原型 — 图表渲染 (Chart.js)
   path: prototype/js/charts.js  v1.8.177
   按屏幕懒加载渲染各 Chart.js 实例，仅渲染一次
   ============================================================ */
'use strict';

const CHART_RENDERED = {};

// 解析 CSS 变量中的 HSL 值（如 --primary: 240 80% 60%）
function cssHsl(varName) {
  const raw = getComputedStyle(document.documentElement).getPropertyValue(varName).trim();
  return raw || '240 80% 60%';
}

// 创建垂直渐变面积填充：顶部带透明度 → 底部全透明
function makeAreaGradient(ctx, varName, topAlpha) {
  const hsl = cssHsl(varName);
  const h = (ctx.canvas && ctx.canvas.height) || 240;
  const g = ctx.createLinearGradient(0, 0, 0, h);
  g.addColorStop(0, 'hsl(' + hsl + ' / ' + topAlpha + ')');
  g.addColorStop(1, 'hsl(' + hsl + ' / 0)');
  return g;
}

// 无障碍回退：为图表画布生成等效数据表，屏幕阅读器可读取（图表不可用时仍可读数）
function attachFallback(id, chart) {
  const canvas = document.getElementById(id);
  if (!canvas) return;
  const tableId = id + '-fallback';
  canvas.setAttribute('role', 'img');
  canvas.setAttribute('aria-describedby', tableId);
  const wrap = canvas.parentElement;
  if (!wrap || wrap.querySelector('.' + tableId)) return;
  const t = document.createElement('div');
  t.className = 'chart-data-fallback ' + tableId;
  t.setAttribute('aria-hidden', 'false');
  let html = '<table class="sr-only-table"><caption>' + (canvas.getAttribute('aria-label') || '图表数据') + '</caption><thead><tr><th>类别</th>';
  chart.data.datasets.forEach(ds => { html += '<th>' + ds.label + '</th>'; });
  html += '</tr></thead><tbody>';
  (chart.data.labels || []).forEach((lab, i) => {
    html += '<tr><th scope="row">' + lab + '</th>';
    chart.data.datasets.forEach(ds => { html += '<td>' + (Array.isArray(ds.data) ? ds.data[i] : '') + '</td>'; });
    html += '</tr>';
  });
  html += '</tbody></table>';
  t.innerHTML = html;
  wrap.appendChild(t);
}
window.attachFallback = attachFallback;

function renderChartsFor(name) {
  if (name === 'dashboard' && !CHART_RENDERED.dashboard) {
    const canvas1 = document.getElementById('dashboardLineChart');
    if (canvas1) {
      const ctx1 = canvas1.getContext('2d');
      const cpuGrad = makeAreaGradient(ctx1, '--primary', 0.28);
      const memGrad = makeAreaGradient(ctx1, '--warning', 0.22);
      CHART_RENDERED.dashboard = new Chart(ctx1, {
      type: 'line',
      data: {
        labels: Array.from({ length: 20 }, (_, i) => (10 - i * 0.5).toFixed(1) + 'm'),
        datasets: [
          { label: 'CPU %', data: Array.from({ length: 20 }, () => 20 + Math.random() * 60), borderColor: 'hsl(var(--primary))', backgroundColor: cpuGrad, tension: .35, fill: true, borderWidth: 2, pointRadius: 0 },
          { label: 'Memory %', data: Array.from({ length: 20 }, () => 60 + Math.random() * 30), borderColor: 'hsl(var(--warning))', backgroundColor: memGrad, tension: .35, fill: true, borderWidth: 2, pointRadius: 0 },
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
    }); }
    attachFallback('dashboardLineChart', CHART_RENDERED.dashboard);
  }
  // 时间范围切换：按范围重新生成标签与数据并更新仪表盘趋势图（修复此前装饰性 tab 不生效）
  const DASHBOARD_RANGES = {
    '1h':  { points: 20, fmt: i => (57 - i * 3) + 'm',  cpuBase: 35, memBase: 62 },
    '6h':  { points: 24, fmt: i => { const m = 345 - i * 15; return Math.floor(m / 60) + ':' + String(m % 60).padStart(2, '0'); }, cpuBase: 40, memBase: 64 },
    '24h': { points: 24, fmt: i => (23 - i) + ':00', cpuBase: 45, memBase: 66 },
  };
  window.updateDashboardRange = function (range) {
    const chart = CHART_RENDERED.dashboard;
    const cfg = DASHBOARD_RANGES[range];
    if (!chart || !cfg) return;
    chart.data.labels = Array.from({ length: cfg.points }, (_, i) => cfg.fmt(i));
    chart.data.datasets[0].data = Array.from({ length: cfg.points }, () => cfg.cpuBase + (Math.random() - 0.5) * 40);
    chart.data.datasets[1].data = Array.from({ length: cfg.points }, () => cfg.memBase + (Math.random() - 0.5) * 24);
    chart.update();
    attachFallback('dashboardLineChart', chart);
  };
  if (name === 'memory' && !CHART_RENDERED.memory) {
    const memCanvas = document.getElementById('memoryLineChart');
    if (memCanvas) {
      const memCtx = memCanvas.getContext('2d');
      const memGrad = makeAreaGradient(memCtx, '--primary', 0.25);
      CHART_RENDERED.memory = new Chart(memCtx, {
      type: 'line',
      data: { labels: Array.from({ length: 24 }, (_, i) => i + ':00'), datasets: [{ label: '已使用 (MB)', data: Array.from({ length: 24 }, (_, i) => 18000 + Math.sin(i / 2) * 1800 + Math.random() * 800), borderColor: 'hsl(var(--primary))', backgroundColor: memGrad, fill: true, tension: .35, borderWidth: 2, pointRadius: 0 }] },
      options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { x: { grid: { display: false }, ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } } }, y: { ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } }, grid: { color: 'hsl(var(--border))' } } } },
    });
    }
    attachFallback('memoryLineChart', CHART_RENDERED.memory);
  }
  if (name === 'disk' && !CHART_RENDERED.disk) {
    const ctx = document.getElementById('diskDoughnut');
    if (ctx) CHART_RENDERED.disk = new Chart(ctx, {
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
    attachFallback('diskDoughnut', CHART_RENDERED.disk);
  }
  if (name === 'monitoring' && !CHART_RENDERED.monitoring) {
    const c1 = document.getElementById('ioBarChart');
    const c2 = document.getElementById('monitoringAreaChart');
    CHART_RENDERED.monitoring = [];
    if (c1) CHART_RENDERED.monitoring.push(new Chart(c1, {
      type: 'bar',
      data: {
        labels: Array.from({ length: 12 }, (_, i) => (10 - i).toFixed(0) + 'm'),
        datasets: [
          { label: '读取 (MB/s)', data: Array.from({ length: 12 }, () => 2 + Math.random() * 30), backgroundColor: 'hsl(var(--primary))' },
          { label: '写入 (MB/s)', data: Array.from({ length: 12 }, () => 1 + Math.random() * 20), backgroundColor: 'hsl(var(--brand-2))' },
        ],
      },
      options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'bottom', labels: { boxWidth: 10, usePointStyle: true, font: { size: 11 } } } }, scales: { x: { grid: { display: false }, ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } } }, y: { ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } }, grid: { color: 'hsl(var(--border))' } } } },
    }));
    if (c2) {
      const monCtx = c2.getContext('2d');
      const monCpuGrad = makeAreaGradient(monCtx, '--primary', 0.22);
      const monMemGrad = makeAreaGradient(monCtx, '--warning', 0.18);
      const monDiskGrad = makeAreaGradient(monCtx, '--info', 0.18);
      CHART_RENDERED.monitoring.push(new Chart(monCtx, {
      type: 'line',
      data: {
        labels: Array.from({ length: 30 }, (_, i) => (30 - i).toFixed(0)),
        datasets: [
          { label: 'CPU', data: Array.from({ length: 30 }, () => 30 + Math.random() * 50), borderColor: 'hsl(var(--primary))', backgroundColor: monCpuGrad, fill: true, tension: .35, borderWidth: 2, pointRadius: 0 },
          { label: '内存', data: Array.from({ length: 30 }, () => 60 + Math.random() * 25), borderColor: 'hsl(var(--warning))', backgroundColor: monMemGrad, fill: true, tension: .35, borderWidth: 2, pointRadius: 0 },
          { label: '磁盘', data: Array.from({ length: 30 }, () => 10 + Math.random() * 40), borderColor: 'hsl(var(--info))', backgroundColor: monDiskGrad, fill: true, tension: .35, borderWidth: 2, pointRadius: 0 },
        ],
      },
      options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'bottom', labels: { usePointStyle: true, boxWidth: 10, font: { size: 11 } } } }, scales: { x: { grid: { display: false }, ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 }, maxTicksLimit: 10 } }, y: { ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } }, grid: { color: 'hsl(var(--border))' } } } },
    }));
    }
    attachFallback('ioBarChart', CHART_RENDERED.monitoring[0]);
    attachFallback('monitoringAreaChart', CHART_RENDERED.monitoring[1]);
  }
  if (name === 'network' && !CHART_RENDERED.network) {
    const netCanvas = document.getElementById('netLineChart');
    if (netCanvas) {
      const netCtx = netCanvas.getContext('2d');
      const netDownGrad = makeAreaGradient(netCtx, '--primary', 0.25);
      const netUpGrad = makeAreaGradient(netCtx, '--brand-2', 0.22);
      CHART_RENDERED.network = new Chart(netCtx, {
      type: 'line',
      data: {
        labels: Array.from({ length: 40 }, (_, i) => i),
        datasets: [
          { label: '下载 (KB/s)', data: Array.from({ length: 40 }, () => 200 + Math.random() * 800), borderColor: 'hsl(var(--primary))', backgroundColor: netDownGrad, fill: true, tension: .35, borderWidth: 2, pointRadius: 0 },
          { label: '上传 (KB/s)', data: Array.from({ length: 40 }, () => 40 + Math.random() * 300), borderColor: 'hsl(var(--brand-2))', backgroundColor: netUpGrad, fill: true, tension: .35, borderWidth: 2, pointRadius: 0 },
        ],
      },
      options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'bottom', labels: { usePointStyle: true, boxWidth: 10, font: { size: 11 } } } }, scales: { x: { display: false }, y: { ticks: { color: 'hsl(var(--muted-foreground))', font: { size: 10 } }, grid: { color: 'hsl(var(--border))' } } } },
    });
    }
    attachFallback('netLineChart', CHART_RENDERED.network);
  }
}

// 主题切换后令已渲染图表跟随 CSS 变量重绘（颜色/网格/文字色）
function repaintCharts() {
  Object.values(CHART_RENDERED).forEach(ch => {
    if (!ch) return;
    if (Array.isArray(ch)) ch.forEach(c => c && c.update && c.update());
    else if (ch.update) ch.update();
  });
}
window.repaintCharts = repaintCharts;
