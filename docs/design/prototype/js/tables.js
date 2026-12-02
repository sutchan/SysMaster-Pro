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
