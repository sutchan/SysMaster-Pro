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

// ============================================================
//  B1 · 消灭死按钮：为所有主 CTA 接真实反馈/占位处理器
// ============================================================
function diskScan() {
  toast('正在重新扫描磁盘…');
  setTimeout(() => { if (window.renderBigFolders) renderBigFolders(); toast('磁盘扫描完成'); }, 700);
}
function diskCleanRecommended() {
  confirmDialog({ title: '清理推荐项？', message: '将清理各磁盘中识别到的可安全删除的推荐项目（缓存、回收站等），不影响个人文件。', okText: '清理', onConfirm: () => toast('已清理推荐项，释放约 3.1 GB') });
}
function netRecheck() {
  toast('正在重新检测网络连接…');
  setTimeout(() => toast('网络检测完成：Office-5G · 12 ms · 稳定'), 700);
}
function systemCleanStart() {
  confirmDialog({ title: '开始系统清理？', message: '将清除临时文件、缓存、回收站等冗余数据。建议在清理前创建系统还原点。', okText: '开始清理', onConfirm: () => toast('系统清理完成，释放 12.4 GB') });
}
function openNewTask() {
  toast('新建计划任务（演示）：请在专家版中配置周期与操作');
}
function execMaintenance(name) {
  toast('正在执行：' + name + '（演示）');
  setTimeout(() => toast(name + ' 已完成'), 700);
}
function copySysInfo() {
  const txt = 'SysMaster-Pro · Windows 11 专业版 23H2 (Build 22631.4169) · i7-12700K · 32GB · RTX 3080 Ti';
  if (navigator.clipboard && navigator.clipboard.writeText) {
    navigator.clipboard.writeText(txt).then(() => toast('系统信息已复制到剪贴板'), () => toast('复制失败（演示）'));
  } else { toast('系统信息已复制到剪贴板（演示）'); }
}
function addStartup() { toast('添加启动项（演示）'); }
function logExport() { toast('已导出日志 (CSV)'); }
function logClear() {
  confirmDialog({ title: '清空日志？', message: '将清除当前显示的全部日志记录，此操作不可撤销。', okText: '清空', onConfirm: () => {
    const b = document.getElementById('logBody'); if (b) b.innerHTML = '';
    toast('日志已清空');
  } });
}
function monitoringExport() { toast('正在导出性能报告（演示）…'); setTimeout(() => toast('性能报告已导出 (PDF)'), 700); }
function monitoringSample() { toast('开始采样（演示）'); }
function optimizeApplyAll() {
  confirmDialog({ title: '一键应用全部推荐优化？', message: '将依次应用启动优化、服务精简、虚拟内存调整等推荐项。部分操作需管理员权限。', okText: '应用全部', onConfirm: () => {
    runOptimizeFlow();
  } });
}

// 一键优化完整流程：进度覆盖层 → 多步骤推进 → 结果汇总 → 健康分更新
function runOptimizeFlow() {
  const overlay = document.getElementById('optimizeProgressOverlay');
  const fill = document.getElementById('optimizeProgressFill');
  const title = document.getElementById('optimizeProgressTitle');
  const sub = document.getElementById('optimizeProgressSub');
  const steps = document.querySelectorAll('#optimizeSteps .optimize-step');
  if (!overlay || !fill) return;

  overlay.classList.add('open');
  enableFocusTrap(overlay);
  fill.style.width = '0%';
  steps.forEach(s => s.classList.remove('active', 'done'));
  try { if (window.lucide) lucide.createIcons(); } catch (e) {}

  const stepCount = steps.length;
  let current = 0;

  function advance() {
    if (current > 0) {
      const prev = steps[current - 1];
      if (prev) { prev.classList.remove('active'); prev.classList.add('done'); }
    }
    if (current < stepCount) {
      const cur = steps[current];
      if (cur) cur.classList.add('active');
      const pct = Math.round(((current + 0.5) / stepCount) * 100);
      fill.style.width = pct + '%';
      title.textContent = '正在优化系统…（' + (current + 1) + '/' + stepCount + '）';
      current++;
      setTimeout(advance, 650 + Math.random() * 350);
    } else {
      // 全部完成
      steps.forEach(s => { s.classList.remove('active'); s.classList.add('done'); });
      fill.style.width = '100%';
      title.textContent = '优化完成';
      sub.textContent = '所有推荐优化项已成功应用';
      setTimeout(() => {
        overlay.classList.remove('open');
        disableFocusTrap();
        // 显示结果汇总卡片
        const resultCard = document.getElementById('optimizeResultCard');
        if (resultCard) { resultCard.style.display = 'block'; resultCard.scrollIntoView({ behavior: 'smooth', block: 'nearest' }); }
        // 更新仪表盘健康分 72 → 90
        updateHealthScore(90, '优秀，系统运行流畅', 'success');
        toast('优化完成：健康分 +18，释放 2.8 GB，开机缩短 14 秒');
      }, 700);
    }
  }
  setTimeout(advance, 400);
}

// 更新仪表盘健康评分（环形进度 + 数字 + 状态）
function updateHealthScore(score, statusText, level) {
  const num = document.getElementById('scoreNum');
  const ring = document.getElementById('scoreRingFill');
  const status = document.getElementById('healthStatusText');
  const dot = document.querySelector('.health-status .status-dot');
  if (num) num.textContent = score;
  if (ring) {
    const circumference = 2 * Math.PI * 38; // r=38
    ring.style.strokeDasharray = circumference.toFixed(2);
    ring.style.strokeDashoffset = (circumference * (1 - score / 100)).toFixed(2);
    if (level === 'success') ring.style.stroke = 'hsl(var(--success))';
    else if (level === 'warning') ring.style.stroke = 'hsl(var(--warning))';
    else ring.style.stroke = 'hsl(var(--primary))';
  }
  if (status) status.textContent = statusText;
  if (dot) {
    if (level === 'success') dot.style.background = 'hsl(var(--success))';
    else if (level === 'warning') dot.style.background = 'hsl(var(--warning))';
    else dot.style.background = 'hsl(var(--primary))';
  }
}
window.updateHealthScore = updateHealthScore;

function optimizeCardApply(title) {
  confirmDialog({ title: '应用「' + title + '」？', message: '该优化将立即生效，必要时会请求管理员权限。', okText: '应用', onConfirm: () => toast('已应用：' + title) });
}
window.diskScan = diskScan;
window.diskCleanRecommended = diskCleanRecommended;
window.netRecheck = netRecheck;
window.systemCleanStart = systemCleanStart;
window.openNewTask = openNewTask;
window.copySysInfo = copySysInfo;
window.addStartup = addStartup;
window.logExport = logExport;
window.logClear = logClear;
window.monitoringExport = monitoringExport;
window.monitoringSample = monitoringSample;
window.optimizeApplyAll = optimizeApplyAll;
window.optimizeCardApply = optimizeCardApply;

// ============================================================
//  B2 · 进程选择模型 + 批量结束（替代永远无效的"先选择"按钮）
// ============================================================
let selectedPids = new Set();
function toggleProcessSelect(pid, cb) {
  if (cb.checked) selectedPids.add(pid); else selectedPids.delete(pid);
  updateEndProcessBtn();
}
function updateEndProcessBtn() {
  const btn = document.getElementById('processEndBtn');
  if (!btn) return;
  const n = selectedPids.size;
  btn.disabled = n === 0;
  btn.title = n ? ('结束选中的 ' + n + ' 个进程') : '请先在表格中勾选进程';
}
function endSelectedProcesses() {
  if (selectedPids.size === 0) { toast('请先在表格中勾选进程'); return; }
  const n = selectedPids.size;
  confirmDialog({
    title: '结束选中的 ' + n + ' 个进程？',
    message: '这些进程的所有窗口将被关闭，未保存的数据会丢失。此操作无法撤销。',
    okText: '结束进程',
    onConfirm: () => {
      for (let i = MOCK_PROCESSES.length - 1; i >= 0; i--) {
        if (selectedPids.has(MOCK_PROCESSES[i].pid)) MOCK_PROCESSES.splice(i, 1);
      }
      selectedPids.clear();
      if (window.renderProcessTable) renderProcessTable();
      updateEndProcessBtn();
      toast('已结束 ' + n + ' 个进程');
    }
  });
}
window.endSelectedProcesses = endSelectedProcesses;
window.toggleProcessSelect = toggleProcessSelect;

// ============================================================
//  B4 · 内存清理级别联动主操作（选项即更新按钮文案与确认内容）
// ============================================================
let selectedCleanLevel = 'deep';
function updateCleanButton() {
  const b = document.getElementById('btnDeepClean');
  if (!b) return;
  const map = { light: '开始轻度清理', medium: '开始中级清理', deep: '开始深度清理' };
  b.innerHTML = '<i data-lucide="sparkles" style="width:16px;height:16px;"></i>' + (map[selectedCleanLevel] || '开始深度清理');
  if (window.lucide) lucide.createIcons();
}
function initCleanupLevels() {
  const levels = document.querySelectorAll('#cleanupLevels > div');
  if (!levels.length) return;
  levels.forEach(el => {
    el.addEventListener('click', () => {
      levels.forEach(d => { d.classList.remove('border-primary', 'bg-primary/5'); d.classList.add('border-border'); });
      el.classList.add('border-primary', 'bg-primary/5');
      el.classList.remove('border-border');
      selectedCleanLevel = el.dataset.level || 'deep';
      updateCleanButton();
    });
  });
  updateCleanButton();
}

// ============================================================
//  D4 · 通知中心（铃铛展开列表，支持已读）
// ============================================================
function renderNotifications() {
  const list = document.getElementById('notifList');
  if (!list) return;
  list.innerHTML = MOCK_NOTIFICATIONS.map(n =>
    '<button class="notif-item notif-' + n.level + '" onclick="showScreen(\'' + n.screen + '\'); closeNotifications();">' +
      '<span class="notif-dot"></span>' +
      '<span class="flex-1 min-w-0 text-left">' +
        '<span class="notif-title">' + n.title + '</span>' +
        '<span class="notif-msg">' + n.msg + '</span>' +
        '<span class="notif-time">' + n.time + '</span>' +
      '</span>' +
      '<i data-lucide="chevron-right" style="width:16px;height:16px;color:hsl(var(--muted-foreground));"></i>' +
    '</button>'
  ).join('');
  if (window.lucide) lucide.createIcons();
}
function updateNotifBadge() {
  const badge = document.getElementById('notifBadge');
  if (!badge) return;
  const unread = MOCK_NOTIFICATIONS.filter(n => !n.read).length;
  badge.style.display = unread ? '' : 'none';
  badge.textContent = unread;
}
function openNotifications() {
  MOCK_NOTIFICATIONS.forEach(n => n.read = true);
  updateNotifBadge();
  renderNotifications();
  const ov = document.getElementById('notifOverlay');
  if (ov) { ov.classList.add('open'); enableFocusTrap(ov); }
}
function closeNotifications() {
  const ov = document.getElementById('notifOverlay');
  if (ov) ov.classList.remove('open');
  disableFocusTrap();
}
window.openNotifications = openNotifications;
window.closeNotifications = closeNotifications;

// ============================================================
//  D6 · 首次引导（简单/专家模式说明，localStorage 记忆）
// ============================================================
function maybeShowOnboarding() {
  try { if (localStorage.getItem('sm-onboarded')) return; } catch (e) {}
  const ov = document.getElementById('onboardOverlay');
  if (ov) { ov.classList.add('open'); enableFocusTrap(ov); }
}
function closeOnboarding() {
  const ov = document.getElementById('onboardOverlay');
  if (ov) ov.classList.remove('open');
  disableFocusTrap();
  try { localStorage.setItem('sm-onboarded', '1'); } catch (e) {}
}
window.closeOnboarding = closeOnboarding;

// --------- About 弹窗 ---------
function openAbout() {
  const ov = document.getElementById('aboutOverlay');
  if (ov) { ov.classList.add('open'); enableFocusTrap(ov); }
}
function closeAbout() {
  const ov = document.getElementById('aboutOverlay');
  if (ov) ov.classList.remove('open');
  disableFocusTrap();
}
window.openAbout = openAbout;
window.closeAbout = closeAbout;

// --------- 骨架加载态演示 ---------
let _skeletonActive = false;
let _skeletonTimer = null;
const _skeletonBackup = new Map();
function toggleSkeletonDemo() {
  const grid = document.getElementById('dashboard-metrics-grid');
  if (!grid) return;
  if (_skeletonActive) {
    // 提前恢复
    _restoreSkeleton();
    return;
  }
  _skeletonActive = true;
  const cards = grid.querySelectorAll(':scope > .card');
  cards.forEach((card, i) => {
    _skeletonBackup.set(i, card.innerHTML);
    card.innerHTML =
      '<div class="p-5">' +
        '<div class="flex items-center gap-2.5">' +
          '<div class="skeleton w-9 h-9 rounded-lg"></div>' +
          '<div class="flex-1 space-y-2">' +
            '<div class="skeleton h-3 w-24"></div>' +
            '<div class="skeleton h-6 w-16"></div>' +
          '</div>' +
          '<div class="skeleton h-5 w-12 rounded-full"></div>' +
        '</div>' +
        '<div class="skeleton h-2 mt-4 rounded-full"></div>' +
        '<div class="skeleton h-3 mt-3 w-40"></div>' +
      '</div>';
  });
  toast('正在加载系统指标…');
  _skeletonTimer = setTimeout(() => {
    _restoreSkeleton();
    toast('系统指标加载完成');
  }, 2200);
}
function _restoreSkeleton() {
  const grid = document.getElementById('dashboard-metrics-grid');
  if (!grid) return;
  const cards = grid.querySelectorAll(':scope > .card');
  cards.forEach((card, i) => {
    if (_skeletonBackup.has(i)) card.innerHTML = _skeletonBackup.get(i);
  });
  _skeletonBackup.clear();
  _skeletonActive = false;
  if (_skeletonTimer) { clearTimeout(_skeletonTimer); _skeletonTimer = null; }
}
window.toggleSkeletonDemo = toggleSkeletonDemo;

document.addEventListener('DOMContentLoaded', () => {
  const ov = document.getElementById('aboutOverlay');
  if (ov) ov.addEventListener('click', e => { if (e.target === ov) closeAbout(); });
});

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
