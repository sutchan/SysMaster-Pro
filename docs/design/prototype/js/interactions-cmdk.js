/* interactions-cmdk.js — 交互逻辑（命令面板 / 手风琴 / 日志过滤 / 初始化）（v1.8.225 自单文件拆分） */
'use strict';

const cmdkOverlay = document.getElementById('cmdkOverlay');
const cmdkInput = document.getElementById('cmdkInput');
const cmdkList = document.getElementById('cmdkList');
const cmdkItems = MOCK_CMDK_ITEMS;
let cmdkActive = 0;
function renderCmdk(q) {
  // 简单版仅展示非 expertOnly 条目，对齐 Rust/Tauri 重写后的简单版/专家版路由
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
      document.querySelectorAll('#dashboardRangeTabs .tab').forEach(x => {
        x.classList.remove('active'); x.setAttribute('aria-selected', 'false');
      });
      t.classList.add('active'); t.setAttribute('aria-selected', 'true');
      const range = t.dataset.range;
      // 短暂加载态（shimmer），体现数据刷新而非瞬时跳变
      const card = document.getElementById('dashboardLineChart')?.closest('.card');
      if (card) { card.classList.add('chart-loading'); }
      setTimeout(() => {
        if (typeof window.updateDashboardRange === 'function') window.updateDashboardRange(range);
        if (card) card.classList.remove('chart-loading');
        if (window.lucide) lucide.createIcons();
      }, 220);
    });
  });
}

// --------- 进程管理：排序 / 导出 / 搜索 / 分页 ---------
let logFilterLevel = 'all'; // 'all' | 'info' | 'success' | 'warning' | 'error'
let logSearchText = ''; // 日志文本搜索（D1 搜索框接线）

function initProcessToolbar() {
  const sortBtn = document.getElementById('processSortBtn');
  if (sortBtn) sortBtn.addEventListener('click', () => { if (window.toggleSort) toggleSort('cpu'); });
  const exportBtn = document.getElementById('processExportBtn');
  if (exportBtn) exportBtn.addEventListener('click', () => { if (window.exportProcessTable) exportProcessTable(); });
  const search = document.getElementById('processSearch');
  if (search) search.addEventListener('input', e => { if (window.filterProcesses) filterProcesses(e.target.value.trim()); });
  const prev = document.getElementById('processPrev');
  if (prev) prev.addEventListener('click', () => { if (window.goToProcessPage) goToProcessPage(-1); });
  const next = document.getElementById('processNext');
  if (next) next.addEventListener('click', () => { if (window.goToProcessPage) goToProcessPage(1); });
  // 表头点击排序
  document.querySelectorAll('#processTable th[data-sort]').forEach(th => {
    th.style.cursor = 'pointer';
    th.addEventListener('click', () => { if (window.toggleSort) toggleSort(th.dataset.sort); });
  });
  updateEndProcessBtn();
}

// --------- 日志管理：按级别过滤 + 文本搜索 ---------
function initLogFilterTabs() {
  document.querySelectorAll('#logFilterTabs .tab').forEach(t => {
    t.addEventListener('click', () => {
      document.querySelectorAll('#logFilterTabs .tab').forEach(x => x.classList.remove('active'));
      t.classList.add('active');
      filterLogs(t.dataset.filter);
    });
  });
  const logSearch = document.getElementById('logSearch');
  if (logSearch) logSearch.addEventListener('input', e => { logSearchText = e.target.value.trim(); filterLogs(logFilterLevel); });
}

// --------- 日志管理：按级别过滤 ---------
function filterLogs(level) {
  logFilterLevel = level || 'all';
  const body = document.getElementById('logBody');
  if (!body) return;
  const q = (logSearchText || '').toLowerCase();
  body.innerHTML = '';
  const rows = MOCK_LOGS.filter(l =>
    (logFilterLevel === 'all' || l[0] === logFilterLevel) &&
    (!q || (l[2] + ' ' + l[3] + ' ' + l[1]).toLowerCase().includes(q))
  );
  if (!rows.length) {
    body.innerHTML = '<div class="empty-state" style="border:0;"><div class="empty-icon"><i data-lucide="search-x" style="width:26px;height:26px;"></i></div><div class="font-semibold text-sm">暂无匹配日志</div><div class="text-xs text-muted-foreground max-w-[240px]">尝试调整筛选条件或清空搜索。</div></div>';
    if (window.lucide) lucide.createIcons();
    return;
  }
  rows.forEach(l => {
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
