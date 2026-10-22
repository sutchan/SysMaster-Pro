/* ============================================================
   SysMaster-Pro 原型 — 应用外壳 (App Shell)
   path: docs/design/prototype/js/app.js  v1.8.193
   Windows 桌面应用外壳：标题栏 / 主题切换 / 界面模式(简单/专家) /
   导航面板折叠 / 屏幕切换 / 窗口控制(demo) / Toast / 全局快捷键
   ============================================================ */
'use strict';

// 单一版本源（E1）：所有界面版本号由此注入，避免各文件头版本漂移
const APP_VERSION = '1.8.193';

// --------- Lucide icons (fallback safe) ---------
try { window.addEventListener('load', () => { if (window.lucide && lucide.createIcons) lucide.createIcons(); }); } catch (e) {}

// --------- Theme toggle (light → dark → contrast 三轮循环) ---------
const themeToggle = document.getElementById('themeToggle');
const iconSun = document.getElementById('iconSun');
const iconMoon = document.getElementById('iconMoon');
const contrastToggle = document.getElementById('contrastToggle');
function applyTheme(theme) {
  const root = document.documentElement;
  const contrast = theme === 'contrast';
  const dark = theme === 'dark' || contrast;
  if (contrast) root.setAttribute('data-theme', 'contrast');
  else if (dark) root.setAttribute('data-theme', 'dark');
  else root.removeAttribute('data-theme');
  // 图标态：浅色显太阳，深色/高对比显月亮（高对比由 contrastToggle 强调）
  iconSun && iconSun.classList.toggle('hidden', dark);
  iconMoon && iconMoon.classList.toggle('hidden', !dark);
  contrastToggle && contrastToggle.setAttribute('aria-pressed', contrast ? 'true' : 'false');
  // 同步原生控件配色（滚动条/<select> 等），并令已渲染图表跟随主题重绘
  root.style.colorScheme = contrast ? 'dark' : (dark ? 'dark' : 'light');
  if (typeof window.repaintCharts === 'function') window.repaintCharts();
}

// 当前是否为深色/高对比主题（供设置开关回填，B6）
function isDarkTheme() {
  const t = document.documentElement.getAttribute('data-theme');
  return t === 'dark' || t === 'contrast';
}
window.isDarkTheme = isDarkTheme;
applyTheme(localStorage.getItem('sm-theme') || 'light');
themeToggle && themeToggle.addEventListener('click', () => {
  const cur = document.documentElement.getAttribute('data-theme') || 'light';
  const next = cur === 'light' ? 'dark' : (cur === 'dark' ? 'contrast' : 'light');
  localStorage.setItem('sm-theme', next);
  applyTheme(next);
  if (window.lucide) lucide.createIcons();
});
contrastToggle && contrastToggle.addEventListener('click', () => {
  const cur = document.documentElement.getAttribute('data-theme') === 'contrast' ? 'light' : 'contrast';
  localStorage.setItem('sm-theme', cur);
  applyTheme(cur);
  if (window.lucide) lucide.createIcons();
});

// --------- UI mode: 简单版 / 专家版 ---------
const UI_MODE_KEY = 'sysmaster.uiMode';
const uiModeToggle = document.getElementById('uiModeToggle');
const iconSimple = document.getElementById('iconSimple');
const iconExpert = document.getElementById('iconExpert');

// 每个导航项按界面模式决定可见性：未标记 data-mode 的高级项仅专家版显示，
// 标记 data-mode="simple" 的核心项两版均显示。整组导航若无可见项则隐藏分组标题。
function applyUiMode(mode) {
  const expert = mode === 'expert';
  window.SM_UI_MODE = mode; // 供命令面板等模块按模式过滤
  document.documentElement.setAttribute('data-ui-mode', mode);
  document.body && document.body.setAttribute('data-ui-mode', mode);
  document.querySelectorAll('.nav-item[data-screen]').forEach(item => {
    const m = item.dataset.mode || 'expert';
    item.classList.toggle('hidden', m === 'expert' && !expert);
  });
  // 隐藏无可见项的分组标题（标题后的兄弟容器内若无可见导航项）
  document.querySelectorAll('.nav-section-title').forEach(title => {
    let list = title.nextElementSibling;
    if (!list) return;
    const hasVisible = Array.from(list.querySelectorAll('.nav-item[data-screen]')).some(i => !i.classList.contains('hidden'));
    title.classList.toggle('hidden', !hasVisible);
    list.classList.toggle('hidden', !hasVisible);
  });
  // 顶栏切换按钮状态
  if (uiModeToggle) uiModeToggle.classList.toggle('expert', expert);
  const label = document.getElementById('uiModeLabel');
  if (label) label.textContent = expert ? '专家版' : '简单版';
  iconSimple && iconSimple.classList.toggle('hidden', expert);
  iconExpert && iconExpert.classList.toggle('hidden', !expert);
  // 若当前所在屏幕为专家版专属，切到简单版时回退仪表盘
  if (!expert) {
    const activeScreen = document.querySelector('.screen.active');
    if (activeScreen && activeScreen.id && activeScreen.dataset.expertOnly === 'true') {
      showScreen('dashboard');
    }
  }
  try { if (window.lucide) lucide.createIcons(); } catch (e) {}
}

function setUiMode(mode) {
  const next = mode === 'expert' ? 'expert' : 'simple';
  localStorage.setItem(UI_MODE_KEY, next);
  applyUiMode(next);
  if (typeof window.renderCmdk === 'function') window.renderCmdk((document.getElementById('cmdkInput') || {}).value || ''); // 切换模式后刷新命令面板过滤
  toast(next === 'expert' ? '已切换到专家版界面' : '已切换到简单版界面');
}
window.setUiMode = setUiMode;

uiModeToggle && uiModeToggle.addEventListener('click', () => {
  const cur = document.documentElement.getAttribute('data-ui-mode') === 'expert' ? 'expert' : 'simple';
  setUiMode(cur === 'expert' ? 'simple' : 'expert');
});
applyUiMode(localStorage.getItem(UI_MODE_KEY) || 'simple');

// 仪表盘指标活数据（仅在仪表盘可见时由 showScreen 触发亦可，这里常驻轻量更新）
try { if (document.getElementById('metricCpu')) startMetricLive(); } catch (e) {}

// --------- Navigation pane collapse (桌面折叠 / 小屏 Rail) ---------
const collapseBtn = document.getElementById('collapseBtn');
const sidebar = document.getElementById('navPane');
collapseBtn && collapseBtn.addEventListener('click', () => {
  sidebar.classList.toggle('is-collapsed');
  if (window.lucide) lucide.createIcons();
});

// --------- Screen switching ---------
const screens = document.querySelectorAll('.screen');
const navItems = document.querySelectorAll('.nav-item[data-screen]');
function showScreen(name) {
  screens.forEach(s => s.classList.toggle('active', s.id === ('screen-' + name)));
  navItems.forEach(n => { const on = n.dataset.screen === name; n.classList.toggle('active', on); n.setAttribute('aria-current', on ? 'page' : 'false'); });
  // 应用窗口外壳：滚动主内容区而非整个窗口
  const mc = document.getElementById('mainContent');
  if (mc) mc.scrollTo({ top: 0, behavior: 'smooth' });
  // lazy redraw charts when they become visible
  requestAnimationFrame(() => { try { renderChartsFor(name); } catch (e) {} });
  if (window.lucide) lucide.createIcons();
}
window.showScreen = showScreen;
navItems.forEach(n => n.addEventListener('click', () => { showScreen(n.dataset.screen); if (window.toggleNavDrawer) closeNavDrawer(); }));

// --------- 仪表盘指标卡轻量活数据 (原型演示) ---------
// 让静态 mock 指标产生小幅自然抖动，配合下方"实时"图表更可信。
// 注意：仅更新数字部分（id 命中的 span），后缀与单位保持在 HTML 中不被覆盖。
function startMetricLive() {
  const targets = [
    { id: 'metricCpu', base: 45, jitter: 8, digits: 0 },
    { id: 'metricMem', base: 24.96, jitter: 0.8, digits: 2 },
    { id: 'metricDisk', base: 445, jitter: 1.5, digits: 0 },
    { id: 'metricNet', base: 2.3, jitter: 1.2, digits: 1 },
  ];
  setInterval(() => {
    targets.forEach(t => {
      const el = document.getElementById(t.id);
      if (!el) return;
      const v = Math.max(0, t.base + (Math.random() - 0.5) * 2 * t.jitter);
      el.textContent = v.toFixed(t.digits);
    });
  }, 2000);
}
window.startMetricLive = startMetricLive;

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
