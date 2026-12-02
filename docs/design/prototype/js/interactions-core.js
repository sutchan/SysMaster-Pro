/* ============================================================
   SysMaster-Pro 原型 — 交互逻辑 (Interactions)
   path: prototype/js/interactions.js  v1.8.177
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
      '<div class="mt-4 flex items-center justify-between"><span class="text-xs text-muted-foreground">上次执行: 2 天前</span><button class="btn btn-outline btn-sm focus-ring" onclick="optimizeCardApply(\'' + c.t + '\')">应用 <i data-lucide="arrow-right" style="width:12px;height:12px;"></i></button></div>';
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

