/* ============================================================
   SysMaster-Pro 原型 — 表格与列表渲染 (Tables & Lists)
   path: prototype/js/tables.js  v1.8.177
   负责把 data.js 中的演示数据填充到各 DOM 容器
   ============================================================ */
'use strict';

// 仪表盘 Top 进程
function renderTopProcesses() {
  const body = document.getElementById('dashboardTopProcesses');
  if (!body) return;
  MOCK_TOP_PROCESSES.forEach(p => {
    const tr = document.createElement('tr');
    tr.innerHTML = '<td><div class="flex items-center gap-2.5"><div class="w-7 h-7 rounded-md grid place-items-center bg-primary/10 text-primary"><i data-lucide="' + p.icon + '" style="width:14px;height:14px;"></i></div><div><div class="text-sm font-medium">' + p.name + '</div><div class="text-[11px] text-muted-foreground">浏览器</div></div></div></td>' +
      '<td class="text-right"><span class="inline-flex items-center gap-1 text-sm justify-end"><span class="w-16 h-1.5 rounded-full bg-muted overflow-hidden"><span style="display:block;height:100%;width:' + (p.cpu * 2) + '%;background:linear-gradient(90deg,hsl(var(--primary)),hsl(var(--brand-2)));"></span></span>' + p.cpu.toFixed(1) + '%</span></td>' +
      '<td class="text-right text-sm">' + p.mem + '</td><td class="text-right text-sm hidden md:table-cell">' + p.disk + '</td>' +
      '<td class="text-right text-sm hidden md:table-cell">' + p.net + '</td>' +
      '<td class="text-right text-xs font-mono text-muted-foreground">' + p.pid + '</td>';
    body.appendChild(tr);
  });
}

// 进程管理表（含排序状态、勾选、过滤、分页与空态）
let processSort = { col: null, dir: 1 }; // dir: 1 升序, -1 降序
const PROCESS_SORT_KEYS = { pid: 'pid', name: 'name', user: 'user', cpu: 'cpu', mem: 'mem', disk: 'disk', net: 'net', pri: 'pri' };
let processFilter = '';
let processPage = 1;
const PROCESS_PAGE_SIZE = 8;

function getFilteredProcesses() {
  let list = getSortedProcesses();
  if (processFilter) {
    const q = processFilter.toLowerCase();
    list = list.filter(p => p.name.toLowerCase().includes(q) || String(p.pid).includes(q) || p.user.toLowerCase().includes(q));
  }
  return list;
}

function renderProcessTable() {
  const body = document.getElementById('processBody');
  const tot = document.getElementById('processTotalCount');
  const filtered = getFilteredProcesses();
  if (tot) tot.textContent = filtered.length;
  if (!body) return;
  body.innerHTML = '';
  const totalPages = Math.max(1, Math.ceil(filtered.length / PROCESS_PAGE_SIZE));
  if (processPage > totalPages) processPage = totalPages;
  const start = (processPage - 1) * PROCESS_PAGE_SIZE;
  const pageRows = filtered.slice(start, start + PROCESS_PAGE_SIZE);
  const pageLabel = document.getElementById('processPageLabel');
  if (pageLabel) pageLabel.textContent = processPage + ' / ' + totalPages;
  const prevBtn = document.getElementById('processPrev');
  const nextBtn = document.getElementById('processNext');
  if (prevBtn) prevBtn.disabled = processPage <= 1;
  if (nextBtn) nextBtn.disabled = processPage >= totalPages;
  if (!pageRows.length) {
    body.innerHTML = '<tr><td colspan="9"><div class="empty-state" style="border:0;"><div class="empty-icon"><i data-lucide="search-x" style="width:26px;height:26px;"></i></div><div class="font-semibold text-sm">未找到匹配进程</div><div class="text-xs text-muted-foreground max-w-[240px]">尝试其他名称或 PID，或重置筛选。</div></div></td></tr>';
    renderSortIndicators();
    if (window.lucide) lucide.createIcons();
    return;
  }
  const priBadge = p => p === 'High' ? 'badge-warning' : 'badge-default';
  pageRows.forEach(p => {
    const sel = selectedPids.has(p.pid);
    const tr = document.createElement('tr');
    tr.className = sel ? 'selected' : '';
    tr.innerHTML = '<td class="text-center" style="width:36px;"><input type="checkbox" class="row-check focus-ring" ' + (sel ? 'checked' : '') + ' onchange="toggleProcessSelect(' + p.pid + ', this)" aria-label="选择 ' + p.name + '" /></td>' +
      '<td><div class="flex items-center gap-2.5"><div class="w-7 h-7 rounded-md grid place-items-center bg-primary/10 text-primary"><i data-lucide="' + p.icon + '" style="width:14px;height:14px;"></i></div><div><div class="text-sm font-medium">' + p.name + '</div><div class="text-[11px] text-muted-foreground">' + p.user + '</div></div></div></td>' +
      '<td class="text-right text-sm">' + p.cpu.toFixed(1) + '%</td>' +
      '<td class="text-right text-sm">' + p.mem + ' MB</td>' +
      '<td class="text-right text-sm hidden md:table-cell">' + p.disk + ' MB/s</td>' +
      '<td class="text-right text-sm hidden md:table-cell">' + p.net + ' KB/s</td>' +
      '<td class="text-right hidden lg:table-cell"><span class="badge ' + priBadge(p.pri) + '">' + p.pri + '</span></td>' +
      '<td class="text-right text-xs font-mono text-muted-foreground">' + p.pid + '</td>' +
      '<td class="text-right"><div class="flex gap-1 justify-end"><button class="btn btn-ghost btn-sm focus-ring" onclick="toast(\'已打开 ' + p.name + ' 的详情\')"><i data-lucide="info" style="width:12px;height:12px;"></i></button><button class="btn btn-destructive btn-sm focus-ring" onclick="confirmKill(' + p.pid + ', \'' + p.name + '\')"><i data-lucide="octagon-x" style="width:12px;height:12px;"></i></button></div></td>';
    body.appendChild(tr);
  });
  renderSortIndicators();
}

function filterProcesses(q) {
  processFilter = q || '';
  processPage = 1;
  renderProcessTable();
}
function goToProcessPage(delta) {
  processPage += delta;
  renderProcessTable();
}
window.filterProcesses = filterProcesses;
window.goToProcessPage = goToProcessPage;

// 按当前排序状态返回进程列表
function getSortedProcesses() {
  const list = MOCK_PROCESSES.slice();
  if (processSort.col && PROCESS_SORT_KEYS[processSort.col]) {
    const key = PROCESS_SORT_KEYS[processSort.col];
    list.sort((a, b) => {
      const av = a[key], bv = b[key];
      if (typeof av === 'number' && typeof bv === 'number') return (av - bv) * processSort.dir;
      return String(av).localeCompare(String(bv), 'zh') * processSort.dir;
    });
  }
  return list;
}

// 切换排序：再次点击同列则反向
function toggleSort(col) {
  if (!PROCESS_SORT_KEYS[col]) return;
  if (processSort.col === col) processSort.dir *= -1;
  else { processSort.col = col; processSort.dir = 1; }
  renderProcessTable();
  toast('已按 ' + col.toUpperCase() + (processSort.dir === 1 ? ' 升序' : ' 降序') + ' 排列');
}

// 渲染表头排序指示符 (▲/▼)
function renderSortIndicators() {
  document.querySelectorAll('#processTable th[data-sort]').forEach(th => {
    const col = th.dataset.sort;
    const label = th.querySelector('.th-label');
    const base = label ? label.textContent : th.textContent.replace(/[ ▲▼]+$/, '').trim();
    const arrow = processSort.col === col ? (processSort.dir === 1 ? ' ▲' : ' ▼') : '';
    th.innerHTML = '<span class="th-label">' + base + '</span>' + arrow;
    th.classList.toggle('sorted', processSort.col === col);
  });
}

// 将进程表导出为 CSV 并触发下载
function exportProcessTable() {
  const header = ['PID', '名称', '用户', 'CPU%', '内存(MB)', '磁盘(MB/s)', '网络(KB/s)', '优先级'];
  const lines = [header.join(',')];
  getSortedProcesses().forEach(p => {
    lines.push([p.pid, p.name, p.user, p.cpu.toFixed(1), p.mem, p.disk, p.net, p.pri].join(','));
  });
  const blob = new Blob(['\ufeff' + lines.join('\n')], { type: 'text/csv;charset=utf-8;' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = 'sysmaster-processes.csv';
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  URL.revokeObjectURL(url);
  toast('已导出进程表 (CSV)');
}
window.exportProcessTable = exportProcessTable;
window.toggleSort = toggleSort;
window.getSortedProcesses = getSortedProcesses;

// 启动项表
function renderStartupTable() {
  const body = document.getElementById('startupBody');
  // D3：统计卡片由真实数据派生，保证与列表自洽
  const enabled = MOCK_STARTUPS.filter(s => s[4]).length;
  const disabled = MOCK_STARTUPS.filter(s => !s[4]).length;
  const suggest = MOCK_STARTUPS.filter(s => s[5]).length;
  const setStat = (id, v) => { const el = document.getElementById(id); if (el) el.textContent = v; };
  setStat('startupEnabled', enabled);
  setStat('startupDisabled', disabled);
  setStat('startupSuggest', suggest);
  setStat('startupBadge', suggest);
  if (!body) return;
  MOCK_STARTUPS.forEach(s => {
    const tr = document.createElement('tr');
    tr.innerHTML = '<td><div class="flex items-center gap-2.5"><div class="w-7 h-7 rounded-md grid place-items-center bg-primary/10 text-primary"><i data-lucide="' + s[6] + '" style="width:14px;height:14px;"></i></div><div><div class="text-sm font-medium">' + s[0] + '</div><div class="text-[11px] text-muted-foreground">路径: C:\\Program Files\\…</div></div></div></td>' +
      '<td class="hidden md:table-cell text-sm text-muted-foreground">' + s[1] + '</td>' +
      '<td class="text-right text-sm font-medium">' + s[2] + '</td>' +
      '<td class="text-right hidden lg:table-cell"><span class="badge ' + (s[3] === '高' ? 'badge-destructive' : s[3] === '中' ? 'badge-warning' : 'badge-success') + '">' + s[3] + '</span></td>' +
      '<td class="text-right"><label class="switch"><input type="checkbox" ' + (s[4] ? 'checked' : '') + (s[5] ? '' : ' disabled') + ' /><div class="switch-slider"></div></label></td>' +
      '<td class="text-right text-xs">' + (s[5] ? '<span class="text-muted-foreground">可选禁用</span>' : '<span class="text-success font-medium">保持启用</span>') + '</td>';
    body.appendChild(tr);
  });
}

// 网络连接表
function renderNetworkTable() {
  const body = document.getElementById('netBody');
  if (!body) return;
  MOCK_NET_CONNECTIONS.forEach(n => {
    const tr = document.createElement('tr');
    tr.innerHTML = '<td><div class="flex items-center gap-2 text-sm font-medium">' + n[0] + '</div></td>' +
      '<td class="text-xs"><span class="badge badge-default">' + n[1] + '</span></td>' +
      '<td class="text-xs font-mono text-muted-foreground">' + n[2] + '</td>' +
      '<td class="text-xs font-mono text-muted-foreground">' + n[3] + '</td>' +
      '<td class="text-right text-sm">' + n[4] + ' KB/s</td>' +
      '<td class="text-right text-sm">' + n[5] + ' KB/s</td>';
    body.appendChild(tr);
  });
}

// 计划任务
function renderSchedules() {
  const body = document.getElementById('scheduleBody');
  if (!body) return;
  MOCK_SCHEDULES.forEach(s => {
    const el = document.createElement('div');
    el.className = 'flex flex-col md:flex-row md:items-center gap-3 p-4 rounded-lg border border-border hover:bg-accent/40 transition-colors';
    el.innerHTML = '<div class="w-9 h-9 rounded-lg grid place-items-center bg-' + s[4] + '/10 text-' + s[4] + '"><i data-lucide="' + s[5] + '" style="width:16px;height:16px;"></i></div>' +
      '<div class="flex-1 min-w-0"><div class="font-semibold text-sm">' + s[0] + '</div><div class="text-xs text-muted-foreground">' + s[1] + ' · 下次执行: 今天 02:00 · 已连续成功 ' + s[3] + ' 次</div></div>' +
      '<div class="flex items-center gap-2"><span class="badge badge-' + (s[2] === '已启用' ? 'success' : 'default') + '">' + s[2] + '</span><label class="switch"><input type="checkbox" ' + (s[2] === '已启用' ? 'checked' : '') + ' /><div class="switch-slider"></div></label><button class="btn btn-ghost btn-sm focus-ring" onclick="toast(\'编辑任务：' + s[0] + '（演示）\')"><i data-lucide="settings" style="width:14px;height:14px;"></i></button></div>';
    body.appendChild(el);
  });
}

// 维护任务
function renderMaintenance() {
  const body = document.getElementById('maintenanceBody');
  if (!body) return;
  MOCK_MAINTENANCE.forEach(m => {
    const el = document.createElement('div');
    el.className = 'card p-5 card-hover';
    el.innerHTML = '<div class="flex items-start justify-between"><div class="w-9 h-9 rounded-lg grid place-items-center bg-' + m[4] + '/10 text-' + m[4] + '"><i data-lucide="' + m[3] + '" style="width:16px;height:16px;"></i></div><button class="btn btn-primary btn-sm focus-ring" onclick="execMaintenance(\'' + m[0] + '\')">执行</button></div>' +
      '<div class="mt-3 font-semibold text-sm">' + m[0] + '</div><div class="text-xs text-muted-foreground mt-1 leading-relaxed">' + m[1] + '</div>' +
      '<div class="mt-4 text-xs text-muted-foreground">' + m[2] + '</div>';
    body.appendChild(el);
  });
}

// 日志
function renderLogs() {
  const body = document.getElementById('logBody');
  if (!body) return;
  const logIcon = lvl => ({ info: 'info', success: 'check-circle-2', warning: 'alert-triangle', error: 'octagon-alert' })[lvl] || 'info';
  const logColor = lvl => ({ info: 'info', success: 'success', warning: 'warning', error: 'destructive' })[lvl] || 'primary';
  MOCK_LOGS.forEach(l => {
    const el = document.createElement('div');
    el.className = 'flex items-start gap-3 px-5 py-3 hover:bg-accent/40 transition-colors';
    el.innerHTML = '<i data-lucide="' + logIcon(l[0]) + '" style="width:16px;height:16px;color:hsl(var(--' + logColor(l[0]) + ')); margin-top:3px; flex-shrink:0;"></i>' +
      '<span class="font-mono text-xs text-muted-foreground min-w-[70px]">' + l[1] + '</span>' +
      '<span class="badge badge-' + logColor(l[0]) + '" style="margin-right:8px; white-space:nowrap;">' + l[0].toUpperCase() + '</span>' +
      '<span class="badge badge-default hidden md:inline-flex" style="margin-right:8px;">' + l[3] + '</span>' +
      '<span class="text-sm flex-1">' + l[2] + '</span>';
    body.appendChild(el);
  });
}

// 设置分组
function renderSettings() {
  const body = document.getElementById('settingsBody');
  if (!body) return;
  MOCK_SETTINGS.forEach(g => {
    const card = document.createElement('div');
    card.className = 'card p-5';
    let inner = '<h3 class="font-semibold text-sm mb-4 flex items-center gap-2"><i data-lucide="sliders-horizontal" style="width:16px;height:16px;color:hsl(var(--primary));"></i>' + g[0] + '</h3><div class="divide-y divide-border">';
    g[1].forEach(([name, desc, checked]) => {
      const isExpertSwitch = name === '专家版界面';
      const isDarkSwitch = name === '深色模式';
      let initChecked;
      if (isExpertSwitch) initChecked = document.documentElement.getAttribute('data-ui-mode') === 'expert';
      else if (isDarkSwitch) initChecked = isDarkTheme(); // B6：按真实主题回填，避免状态失真
      else initChecked = !!checked;
      const settingKey = isExpertSwitch ? 'ui-mode' : (isDarkSwitch ? 'dark-mode' : '');
      inner += '<div class="flex items-start justify-between py-3"><div class="pr-4"><div class="text-sm font-medium">' + name + '</div><div class="text-xs text-muted-foreground mt-1 leading-relaxed">' + desc + '</div></div><label class="switch"><input type="checkbox" data-setting="' + settingKey + '" ' + (initChecked ? 'checked' : '') + ' /><div class="switch-slider"></div></label></div>';
    });
    inner += '</div>';
    card.innerHTML = inner;
    // 绑定"专家版界面"开关 → 切换 UI 模式
    const modeInput = card.querySelector('input[data-setting="ui-mode"]');
    if (modeInput) modeInput.addEventListener('change', () => {
      if (window.setUiMode) setUiMode(modeInput.checked ? 'expert' : 'simple');
    });
    // 绑定"深色模式"开关 → 应用/取消深色主题（B6）
    const darkInput = card.querySelector('input[data-setting="dark-mode"]');
    if (darkInput) darkInput.addEventListener('change', () => {
      const cur = document.documentElement.getAttribute('data-theme');
      const target = darkInput.checked ? (cur === 'contrast' ? 'contrast' : 'dark') : 'light';
      if (window.applyTheme) applyTheme(target);
    });
    body.appendChild(card);
  });
}

// 组件库：色彩令牌
function renderColorTokens() {
  const container = document.getElementById('colorTokens');
  if (!container) return;
  MOCK_PALETTE.forEach(([name, token, fallback]) => {
    const d = document.createElement('div');
    d.className = 'flex flex-col items-center gap-2 p-3 rounded-lg border border-border hover:bg-accent/40 transition-colors';
    d.innerHTML = '<div class="w-full h-14 rounded-lg border border-border" style="background:hsl(var(--' + token + '));"></div><div class="text-xs font-medium">' + name + '</div><div class="text-[10px] text-muted-foreground font-mono">--' + token + '</div>';
    container.appendChild(d);
  });
}

// 组件库：间距与圆角演示
function renderSpacingRadius() {
  const spacing = document.getElementById('spacingDemo');
  if (spacing) {
    [4, 8, 12, 16, 24, 32].forEach(n => {
      const d = document.createElement('div');
      d.className = 'flex flex-col items-center';
      d.innerHTML = '<div class="bg-primary rounded-md" style="width:' + n + 'px; height:' + n + 'px;"></div><div class="text-[10px] text-muted-foreground mt-1 font-mono">' + n + 'px</div>';
      spacing.appendChild(d);
    });
  }
  const radius = document.getElementById('radiusDemo');
  if (radius) {
    [0, 4, 8, 16].forEach(n => {
      const d = document.createElement('div');
      d.className = 'flex flex-col items-center';
      d.innerHTML = '<div class="w-full h-16 bg-primary/20 border border-border" style="border-radius:' + n + 'px;"></div><div class="text-[10px] text-muted-foreground mt-1 font-mono">radius ' + n + 'px</div>';
      radius.appendChild(d);
    });
  }
}

// 初始化所有表格/列表渲染
function initTables() {
  renderTopProcesses();
  renderProcessTable();
  renderStartupTable();
  renderNetworkTable();
  renderSchedules();
  renderMaintenance();
  renderLogs();
  renderSettings();
  renderColorTokens();
  renderSpacingRadius();
}
