/* app-runtime.js — 应用外壳（Toast / InfoBar / 表格启动）（v1.8.225 自单文件拆分） */
'use strict';

// --------- Toast ---------
// 安全：msg / title 一律走 textContent 赋值，不再拼进 innerHTML。
// 原实现用字符串拼接写 innerHTML，属 DOM XSS sink——当前所有调用点传的都是
// 静态文案或 mock 数据，故暂不可利用；但原型后续若把真实进程名 / 路径
// （可含 `<`、`"`）拼进来即成漏洞。改为 DOM 构造后该类风险从根上消失。
function _textSpan(className) {
  const s = document.createElement('span');
  s.className = className;
  return s;
}

function toast(msg) {
  const root = document.getElementById('toastRoot');
  if (!root) return;
  const el = document.createElement('div');
  el.className = 'toast';
  const wrap = document.createElement('div');
  wrap.className = 'flex items-center gap-2';
  const dot = document.createElement('span');
  dot.className = 'w-2 h-2 rounded-full bg-primary';
  dot.style.flexShrink = '0';
  const text = _textSpan('text-sm font-medium');
  text.textContent = msg == null ? '' : String(msg);
  wrap.appendChild(dot);
  wrap.appendChild(text);
  el.appendChild(wrap);
  root.appendChild(el);
  setTimeout(() => { el.style.opacity = 0; el.style.transform = 'translateY(6px)'; el.style.transition = 'all .2s'; }, 2200);
  setTimeout(() => el.remove(), 2500);
}
window.toast = toast;

// --------- Fluent InfoBar（非阻塞内联提示，对齐 winui-design） ---------
const INFOBAR_ICONS = { info: 'info', success: 'check-circle-2', warning: 'alert-triangle', error: 'alert-circle' };
function showInfoBar(title, msg, severity = 'info', timeout = 5000) {
  const region = document.getElementById('infobarRegion');
  if (!region) return;
  severity = INFOBAR_ICONS[severity] ? severity : 'info';
  const bar = document.createElement('div');
  bar.className = 'infobar';
  bar.setAttribute('data-severity', severity);
  bar.setAttribute('role', 'status');
  // 安全：同 toast()，标题与正文改用 textContent，不拼 innerHTML。
  // severity 已在上面白名单校验过，仅用作 data 属性与图标名。
  const icon = document.createElement('i');
  icon.className = 'infobar-icon';
  icon.setAttribute('data-lucide', INFOBAR_ICONS[severity]);
  icon.style.width = '18px';
  icon.style.height = '18px';
  icon.style.color = 'var(--infobar-accent)';
  const barBody = document.createElement('div');
  barBody.className = 'infobar-body';
  const titleEl = _textSpan('infobar-title');
  titleEl.textContent = title == null ? '' : String(title);
  barBody.appendChild(titleEl);
  if (msg) {
    const msgEl = _textSpan('infobar-msg');
    msgEl.textContent = String(msg);
    barBody.appendChild(msgEl);
  }
  const closeBtn = document.createElement('button');
  closeBtn.className = 'infobar-close';
  closeBtn.setAttribute('aria-label', '关闭提示');
  const xIcon = document.createElement('i');
  xIcon.setAttribute('data-lucide', 'x');
  xIcon.style.width = '14px';
  xIcon.style.height = '14px';
  closeBtn.appendChild(xIcon);
  bar.appendChild(icon);
  bar.appendChild(barBody);
  bar.appendChild(closeBtn);
  const close = () => { bar.style.opacity = 0; bar.style.transform = 'translateY(-6px)'; bar.style.transition = 'all .2s'; setTimeout(() => bar.remove(), 200); };
  closeBtn.addEventListener('click', close);
  region.appendChild(bar);
  if (window.lucide) lucide.createIcons();
  if (timeout) setTimeout(close, timeout);
}
window.showInfoBar = showInfoBar;

// --------- Global keyboard shortcuts ---------
document.addEventListener('keydown', e => {
  if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k') { e.preventDefault(); cmdkOverlay.classList.contains('open') ? closeCmdk() : openCmdk(); }
  if (e.key === 'Escape') { closeConfirm(); closeCmdk(); }
});

// --------- Live ticker ---------
setInterval(() => {
  // no heavy updates, keep UI stable — just re-emit icons if missing
  try { if (window.lucide) lucide.createIcons(); } catch (e) {}
}, 10000);

// --------- Rail 气泡（窄屏/收起态启用导航名称提示） ---------
function syncRail() {
  const pane = document.querySelector('.nav-pane');
  if (!pane) return;
  pane.classList.toggle('rail', window.innerWidth <= 1024 || pane.classList.contains('collapsed'));
}
window.syncRail = syncRail;
window.addEventListener('resize', syncRail);

// --------- 移动端导航抽屉（E4：≤768px 用汉堡 Drawer 替代 icon Rail）---------
function toggleNavDrawer() {
  const pane = document.getElementById('navPane');
  const bd = document.getElementById('navBackdrop');
  if (!pane) return;
  const open = pane.classList.toggle('drawer-open');
  if (bd) bd.classList.toggle('show', open);
}
function closeNavDrawer() {
  const pane = document.getElementById('navPane');
  const bd = document.getElementById('navBackdrop');
  if (pane) pane.classList.remove('drawer-open');
  if (bd) bd.classList.remove('show');
}
window.toggleNavDrawer = toggleNavDrawer;
window.closeNavDrawer = closeNavDrawer;

// --------- 全局演示数据标注（D1：所有含 mock 数值的屏统一角标）---------
function tagDemoData() {
  document.querySelectorAll('.screen').forEach(s => {
    if (s.querySelector('.demo-chip')) return; // 已有则跳过（如仪表盘）
    const h = s.querySelector('h1');
    if (!h) return;
    const chip = document.createElement('span');
    chip.className = 'demo-chip';
    chip.textContent = '演示数据';
    chip.title = '本页面指标为演示数据，非真实系统读数';
    h.insertAdjacentElement('afterend', chip);
  });
}
window.tagDemoData = tagDemoData;

// --------- Boot ---------
initTables();
initInteractions();
syncRail();
tagDemoData();                              // D1：统一演示数据角标
if (typeof updateNotifBadge === 'function') updateNotifBadge(); // D4：未读角标
// E1：单一版本源注入标题徽标与页脚
const vb = document.getElementById('appVersionBadge'); if (vb) vb.textContent = 'v' + APP_VERSION;
const vf = document.getElementById('appVersionFooter'); if (vf) vf.textContent = '© 2026 SysMaster-Pro · Rust/Tauri 桌面应用原型 v' + APP_VERSION + ' · 仅供产品评审';
setTimeout(() => {
  renderChartsFor('dashboard');
  if (window.lucide) lucide.createIcons();
  maybeShowOnboarding();                   // D6：首次引导
}, 50);
