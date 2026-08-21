/* ============================================================
   SysMaster-Pro 原型 — 交互逻辑 (Interactions)
   path: prototype/js/interactions.js  v1.8.15
   confirm 对话框 / 命令面板 / 手风琴 / 清理级别选择 /
   仪表盘时间范围 / 热力图与内存条等动态渲染
   ============================================================ */
'use strict';

// --------- CPU 热力图 ---------
function renderCpuHeatmap() {
  const el = document.getElementById('cpuHeatmap');
  if (!el) return;
  MOCK_CPU_HEATMAP.forEach((v, i) => {
    const cell = document.createElement('div');
    cell.className = 'rounded-md text-center text-[10px] py-2 font-mono cursor-pointer transition-transform hover:scale-105';
    cell.style.background = 'linear-gradient(135deg,hsl(var(--primary)/' + (v / 100) + '),hsl(var(--brand-2)/' + (v / 120) + '))';
    cell.style.color = v > 40 ? 'white' : 'hsl(var(--foreground))';
    cell.title = 'Core #' + (i + 1) + ' · ' + v + '%';
    cell.textContent = 'C' + (i + 1) + '\n' + v + '%';
    cell.style.whiteSpace = 'pre';
    el.appendChild(cell);
  });
}

// --------- 内存占用细分条 ---------
function renderMemoryBars() {
  const container = document.getElementById('memoryBars');
  if (!container) return;
  MOCK_MEMORY_BARS.forEach(it => {
    const d = document.createElement('div');
    d.className = 'border border-border rounded-lg p-3 text-center bg-card';
    d.innerHTML = '<div class="text-xs text-muted-foreground">' + it.label + '</div><div class="font-semibold mt-0.5">' + it.value + '</div><div class="progress mt-2 h-1.5"><div class="progress-fill" style="width:' + it.pct + '%; background:' + (it.color === 'transparent' ? 'hsl(var(--muted))' : 'linear-gradient(90deg,hsl(' + it.color + '),hsl(var(--brand-2)))') + ';"></div></div><div class="text-[11px] text-muted-foreground mt-1">' + it.pct + '%</div>';
    container.appendChild(d);
  });
}

// --------- 清理级别选择器 ---------
function initCleanupLevels() {
  const levels = document.querySelectorAll('#cleanupLevels > div');
  if (!levels.length) return;
  levels.forEach(el => {
    el.addEventListener('click', () => {
      levels.forEach(d => { d.classList.remove('border-primary', 'bg-primary/5'); d.classList.add('border-border'); });
      el.classList.add('border-primary', 'bg-primary/5');
      el.classList.remove('border-border');
    });
  });
}

// --------- 大文件夹 ---------
function renderBigFolders() {
  const container = document.getElementById('bigFolders');
  if (!container) return;
  MOCK_BIG_FOLDERS.forEach(([name, size, pct]) => {
    const d = document.createElement('div');
    d.innerHTML = '<div class="flex items-center justify-between text-sm"><div class="flex items-center gap-2"><i data-lucide="folder" style="width:14px;height:14px;color:hsl(var(--primary));"></i><span class="font-mono text-xs">' + name + '</span></div><span class="font-semibold">' + size + ' GB</span></div><div class="progress mt-1.5 h-1.5"><div class="progress-fill" style="width:' + pct + '%;"></div></div>';
    container.appendChild(d);
  });
}

// --------- 清理项 ---------
function renderCleanupItems() {
  const container = document.getElementById('cleanupItems');
  if (!container) return;
  MOCK_CLEANUP_ITEMS.forEach(([name, desc, size, checked]) => {
    const d = document.createElement('div');
    d.className = 'flex items-start gap-3 py-3';
    d.innerHTML = '<label class="switch" style="margin-top:4px;"><input type="checkbox" ' + (checked ? 'checked' : '') + ' /><div class="switch-slider"></div></label>' +
      '<div class="flex-1"><div class="flex items-center justify-between"><div class="font-medium text-sm">' + name + '</div><div class="font-mono text-xs text-primary">' + size + ' GB</div></div><div class="text-xs text-muted-foreground mt-1">' + desc + '</div><div class="progress mt-2 h-1"><div class="progress-fill" style="width:' + (size * 6) + '%;"></div></div></div>';
    container.appendChild(d);
  });
}

// --------- 优化卡片 ---------
function renderOptimizeCards() {
  const container = document.getElementById('optimizeCards');
  if (!container) return;
  MOCK_OPTIMIZE_CARDS.forEach(c => {
    const el = document.createElement('div');
    el.className = 'card p-5 card-hover cursor-pointer';
    el.innerHTML = '<div class="flex items-start justify-between"><div class="w-9 h-9 rounded-lg grid place-items-center bg-' + c.color + '/10 text-' + c.color + '"><i data-lucide="' + c.icon + '" style="width:16px;height:16px;"></i></div><span class="badge badge-' + c.color + '">' + c.badge + '</span></div>' +
      '<div class="mt-3 font-semibold text-sm">' + c.t + '</div><div class="text-xs text-muted-foreground mt-1 leading-relaxed">' + c.desc + '</div>' +
      '<div class="mt-4 flex items-center justify-between"><span class="text-xs text-muted-foreground">上次执行: 2 天前</span><button class="btn btn-outline btn-sm focus-ring">应用 <i data-lucide="arrow-right" style="width:12px;height:12px;"></i></button></div>';
    container.appendChild(el);
  });
}

// --------- Focus trap (对话框/命令面板) ---------
// 锁定 Tab 焦点在浮层内，避免焦点跑出到背景页面
let focusTrapRoot = null;
function enableFocusTrap(root) {
  if (!root) return;
  focusTrapRoot = root;
}
function disableFocusTrap() { focusTrapRoot = null; }
document.addEventListener('keydown', e => {
  if (e.key !== 'Tab' || !focusTrapRoot) return;
  const nodes = focusTrapRoot.querySelectorAll('button, [href], input, select, textarea, [tabindex]:not([tabindex="-1"])');
  if (!nodes.length) return;
  const first = nodes[0];
  const last = nodes[nodes.length - 1];
  if (e.shiftKey && document.activeElement === first) { e.preventDefault(); last.focus(); }
  else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
});

// --------- Confirm dialog (destructive actions) ---------
const confirmOverlay = document.getElementById('confirmOverlay');
const confirmTitle = document.getElementById('confirmTitle');
const confirmMsg = document.getElementById('confirmMsg');
const confirmOk = document.getElementById('confirmOk');
const confirmCancel = document.getElementById('confirmCancel');
let confirmCallback = null;
function confirmDialog(opts) {
  confirmTitle.textContent = opts.title || '确认操作';
  confirmMsg.textContent = opts.message || '';
  confirmOk.textContent = opts.okText || '确认';
  confirmOk.className = 'btn focus-ring ' + (opts.danger === false ? 'btn-primary' : 'btn-destructive');
  confirmCallback = opts.onConfirm || null;
  confirmOverlay.classList.add('open');
  enableFocusTrap(confirmOverlay);
  confirmCancel.focus();
}
function closeConfirm() { confirmOverlay.classList.remove('open'); confirmCallback = null; disableFocusTrap(); }
confirmCancel.addEventListener('click', closeConfirm);
confirmOk.addEventListener('click', () => { const cb = confirmCallback; closeConfirm(); if (cb) cb(); });
confirmOverlay.addEventListener('click', e => { if (e.target === confirmOverlay) closeConfirm(); });
function confirmKill(pid, name) {
  confirmDialog({ title: '结束进程 ' + name + '？', message: '这将关闭该进程的所有窗口，未保存的数据会丢失。此操作无法撤销。', okText: '结束进程', onConfirm: () => toast('已结束进程 ' + name + ' (PID ' + pid + ')') });
}
function confirmClean() {
  confirmDialog({ title: '执行深度系统清理？', message: '将清理临时文件、缓存与待机列表，并优化虚拟内存（需管理员权限）。建议先创建还原点。', okText: '开始清理', onConfirm: () => toast('深度清理已完成，释放 1.42 GB') });
}
window.confirmKill = confirmKill;
window.confirmClean = confirmClean;

// --------- Command palette (Ctrl+K) ---------
const cmdkOverlay = document.getElementById('cmdkOverlay');
const cmdkInput = document.getElementById('cmdkInput');
const cmdkList = document.getElementById('cmdkList');
const cmdkItems = MOCK_CMDK_ITEMS;
let cmdkActive = 0;
function renderCmdk(q) {
  // 简单版仅展示非 expertOnly 条目，对齐 Flutter filteredNavigationItems
  const mode = window.SM_UI_MODE || 'simple';
  const ql = q.toLowerCase();
  const list = cmdkItems.filter(i =>
    (mode === 'expert' || !i.expertOnly) &&
    (i.label.includes(q) ||
      (i.screen || '').includes(ql) ||
      (i.keywords || '').toLowerCase().includes(ql))
  );
  cmdkActive = 0;
  cmdkList.innerHTML = list.length ? list.map((i, idx) => '<div class="cmdk-item' + (idx === 0 ? ' active' : '') + '" data-screen="' + i.screen + '" role="option" aria-selected="' + (idx === 0) + '"><i data-lucide="' + i.icon + '"></i>' + i.label + '</div>').join('') : '<div class="cmdk-item" style="cursor:default;color:hsl(var(--muted-foreground));">无匹配结果</div>';
  if (window.lucide) lucide.createIcons();
}
window.renderCmdk = renderCmdk;
function openCmdk() {
  cmdkInput.setAttribute('role', 'combobox');
  cmdkInput.setAttribute('aria-expanded', 'true');
  cmdkInput.setAttribute('aria-controls', 'cmdkList');
  cmdkInput.setAttribute('aria-autocomplete', 'list');
  cmdkInput.value = '';
  renderCmdk('');
  cmdkOverlay.classList.add('open');
  enableFocusTrap(cmdkOverlay);
  setTimeout(() => cmdkInput.focus(), 20);
}
function closeCmdk() {
  cmdkInput.setAttribute('aria-expanded', 'false');
  cmdkOverlay.classList.remove('open');
  disableFocusTrap();
}
cmdkInput.addEventListener('input', e => renderCmdk(e.target.value.trim()));
cmdkList.addEventListener('click', e => { const it = e.target.closest('.cmdk-item[data-screen]'); if (it) { showScreen(it.dataset.screen); closeCmdk(); } });
cmdkInput.addEventListener('keydown', e => {
  const items = cmdkList.querySelectorAll('.cmdk-item[data-screen]');
  if (e.key === 'ArrowDown') { e.preventDefault(); cmdkActive = Math.min(cmdkActive + 1, items.length - 1); }
  else if (e.key === 'ArrowUp') { e.preventDefault(); cmdkActive = Math.max(cmdkActive - 1, 0); }
  else if (e.key === 'Enter') { e.preventDefault(); if (items[cmdkActive]) { showScreen(items[cmdkActive].dataset.screen); closeCmdk(); } return; }
  else if (e.key === 'Escape') { closeCmdk(); return; }
  items.forEach((el, i) => el.classList.toggle('active', i === cmdkActive));
});
cmdkOverlay.addEventListener('click', e => { if (e.target === cmdkOverlay) closeCmdk(); });

// --------- Accordion toggle ---------
function initAccordions() {
  document.querySelectorAll('.accordion-trigger').forEach(t => {
    t.addEventListener('click', () => { t.parentElement.classList.toggle('open'); });
  });
}

// --------- Dashboard range tabs (re-render chart) ---------
function initDashboardRangeTabs() {
  document.querySelectorAll('#dashboardRangeTabs .tab').forEach(t => {
    t.addEventListener('click', () => {
      document.querySelectorAll('#dashboardRangeTabs .tab').forEach(x => x.classList.remove('active'));
      t.classList.add('active');
      const range = t.dataset.range;
      const pts = range === '24h' ? 48 : range === '6h' ? 24 : 20;
      const labels = Array.from({ length: pts }, (_, i) => String(pts - i) + (range === '24h' ? 'h' : range === '6h' ? '0' : 'm'));
      if (window.__dashChart) {
        window.__dashChart.data.labels = labels;
        window.__dashChart.data.datasets[0].data = Array.from({ length: pts }, () => 20 + Math.random() * 60);
        window.__dashChart.data.datasets[1].data = Array.from({ length: pts }, () => 60 + Math.random() * 30);
        window.__dashChart.update();
      }
    });
  });
}

// --------- 进程管理：排序 / 导出 ---------
let logFilterLevel = 'all'; // 'all' | 'info' | 'success' | 'warning' | 'error'

function initProcessToolbar() {
  const sortBtn = document.getElementById('processSortBtn');
  if (sortBtn) sortBtn.addEventListener('click', () => { if (window.toggleSort) toggleSort('cpu'); });
  const exportBtn = document.getElementById('processExportBtn');
  if (exportBtn) exportBtn.addEventListener('click', () => { if (window.exportProcessTable) exportProcessTable(); });
  // 表头点击排序
  document.querySelectorAll('#processTable th[data-sort]').forEach(th => {
    th.style.cursor = 'pointer';
    th.addEventListener('click', () => { if (window.toggleSort) toggleSort(th.dataset.sort); });
  });
}

// --------- 日志管理：按级别过滤 ---------
function filterLogs(level) {
  logFilterLevel = level || 'all';
  const body = document.getElementById('logBody');
  if (!body) return;
  body.innerHTML = '';
  MOCK_LOGS.filter(l => logFilterLevel === 'all' || l[0] === logFilterLevel).forEach(l => {
    const logIcon = { info: 'info', success: 'check-circle-2', warning: 'alert-triangle', error: 'octagon-alert' }[l[0]] || 'info';
    const logColor = { info: 'info', success: 'success', warning: 'warning', error: 'destructive' }[l[0]] || 'primary';
    const el = document.createElement('div');
    el.className = 'flex items-start gap-3 px-5 py-3 hover:bg-accent/40 transition-colors';
    el.innerHTML = '<i data-lucide="' + logIcon + '" style="width:16px;height:16px;color:hsl(var(--' + logColor + ')); margin-top:3px; flex-shrink:0;"></i>' +
      '<span class="font-mono text-xs text-muted-foreground min-w-[70px]">' + l[1] + '</span>' +
      '<span class="badge badge-' + logColor + '" style="margin-right:8px; white-space:nowrap;">' + l[0].toUpperCase() + '</span>' +
      '<span class="badge badge-default hidden md:inline-flex" style="margin-right:8px;">' + l[3] + '</span>' +
      '<span class="text-sm flex-1">' + l[2] + '</span>';
    body.appendChild(el);
  });
  if (window.lucide) lucide.createIcons();
}
window.filterLogs = filterLogs;

function initLogFilterTabs() {
  document.querySelectorAll('#logFilterTabs .tab').forEach(t => {
    t.addEventListener('click', () => {
      document.querySelectorAll('#logFilterTabs .tab').forEach(x => x.classList.remove('active'));
      t.classList.add('active');
      filterLogs(t.dataset.filter);
    });
  });
}

// 初始化所有交互
function initInteractions() {
  renderCpuHeatmap();
  renderMemoryBars();
  initCleanupLevels();
  renderBigFolders();
  renderCleanupItems();
  renderOptimizeCards();
  initAccordions();
  initDashboardRangeTabs();
  initProcessToolbar();
  initLogFilterTabs();
}
