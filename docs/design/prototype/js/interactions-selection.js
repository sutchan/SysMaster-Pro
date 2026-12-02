/* interactions-selection.js — 交互逻辑（进程选择 / 清理级别 / 通知）（v1.8.225 自单文件拆分） */
'use strict';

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

