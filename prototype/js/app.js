/* ============================================================
   SysMaster-Pro 原型 — 应用外壳 (App Shell)
   path: prototype/js/app.js  v1.8.15
   主题切换 / 界面模式(简单/专家) / 侧栏折叠 / 屏幕切换 /
   移动端导航 / Toast / 全局快捷键 / 状态刷新
   ============================================================ */
'use strict';

// --------- Lucide icons (fallback safe) ---------
try { window.addEventListener('load', () => { if (window.lucide && lucide.createIcons) lucide.createIcons(); }); } catch (e) {}

// --------- Theme toggle ---------
const themeToggle = document.getElementById('themeToggle');
const iconSun = document.getElementById('iconSun');
const iconMoon = document.getElementById('iconMoon');
function applyTheme(theme) {
  if (theme === 'dark') { document.documentElement.setAttribute('data-theme', 'dark'); iconSun && iconSun.classList.add('hidden'); iconMoon && iconMoon.classList.remove('hidden'); }
  else { document.documentElement.removeAttribute('data-theme'); iconMoon && iconMoon.classList.add('hidden'); iconSun && iconSun.classList.remove('hidden'); }
  // 同步原生控件配色（滚动条/<select> 等），并令已渲染图表跟随主题重绘
  document.documentElement.style.colorScheme = theme === 'dark' ? 'dark' : 'light';
  if (typeof window.repaintCharts === 'function') window.repaintCharts();
}
applyTheme(localStorage.getItem('sm-theme') || 'light');
themeToggle && themeToggle.addEventListener('click', () => {
  const cur = document.documentElement.getAttribute('data-theme') === 'dark' ? 'dark' : 'light';
  const next = cur === 'dark' ? 'light' : 'dark';
  localStorage.setItem('sm-theme', next);
  applyTheme(next);
  if (window.lucide) lucide.createIcons();
});

// --------- UI mode: 简单版 / 专家版 ---------
const UI_MODE_KEY = 'sm-ui-mode';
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

// --------- Sidebar collapse ---------
const collapseBtn = document.getElementById('collapseBtn');
const sidebar = document.getElementById('sidebar');
collapseBtn && collapseBtn.addEventListener('click', () => {
  sidebar.classList.toggle('collapsed');
  if (window.lucide) lucide.createIcons();
});

// --------- Screen switching ---------
const screens = document.querySelectorAll('.screen');
const navItems = document.querySelectorAll('.nav-item[data-screen]');
function showScreen(name) {
  screens.forEach(s => s.classList.toggle('active', s.id === ('screen-' + name)));
  navItems.forEach(n => { const on = n.dataset.screen === name; n.classList.toggle('active', on); n.setAttribute('aria-current', on ? 'page' : 'false'); });
  window.scrollTo({ top: 0, behavior: 'smooth' });
  // lazy redraw charts when they become visible
  requestAnimationFrame(() => { try { renderChartsFor(name); } catch (e) {} });
  if (window.lucide) lucide.createIcons();
}
window.showScreen = showScreen;
navItems.forEach(n => n.addEventListener('click', () => showScreen(n.dataset.screen)));

// --------- Mobile nav toggle + backdrop ---------
const mobileBtn = document.getElementById('mobileMenuBtn');
const navBackdrop = document.getElementById('navBackdrop');
function closeMobileNav() { sidebar.classList.remove('mobile-open'); navBackdrop.classList.remove('show'); }
mobileBtn && mobileBtn.addEventListener('click', () => {
  if (window.innerWidth <= 768) {
    const open = sidebar.classList.toggle('mobile-open');
    navBackdrop.classList.toggle('show', open);
  }
  else { sidebar.classList.toggle('collapsed'); }
});
navBackdrop && navBackdrop.addEventListener('click', closeMobileNav);
navItems.forEach(n => n.addEventListener('click', () => { if (window.innerWidth <= 768) closeMobileNav(); }));

// --------- 仪表盘指标卡轻量活数据 (原型演示) ---------
// 让静态 mock 指标产生小幅自然抖动，配合下方"实时"图表更可信。
function startMetricLive() {
  const targets = [
    { id: 'metricCpu', base: 2.1, jitter: 1.5, suffix: '%', digits: 1 },
    { id: 'metricMem', base: 8.2, jitter: 0.6, suffix: ' GB', digits: 1 },
    { id: 'metricTemp', base: 47, jitter: 3, suffix: '°C', digits: 0 },
    { id: 'metricNet', base: 1.9, jitter: 0.8, suffix: ' MB/s', digits: 1 },
  ];
  setInterval(() => {
    targets.forEach(t => {
      const el = document.getElementById(t.id);
      if (!el) return;
      const v = Math.max(0, t.base + (Math.random() - 0.5) * 2 * t.jitter);
      el.textContent = v.toFixed(t.digits) + t.suffix;
    });
  }, 2000);
}
window.startMetricLive = startMetricLive;

// --------- Toast ---------
function toast(msg) {
  const root = document.getElementById('toastRoot');
  const el = document.createElement('div');
  el.className = 'toast';
  el.innerHTML = '<div class="flex items-center gap-2"><span class="w-2 h-2 rounded-full bg-primary" style="flex-shrink:0;"></span><span class="text-sm font-medium">' + msg + '</span></div>';
  root.appendChild(el);
  setTimeout(() => { el.style.opacity = 0; el.style.transform = 'translateY(6px)'; el.style.transition = 'all .2s'; }, 2200);
  setTimeout(() => el.remove(), 2500);
}
window.toast = toast;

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

// --------- Boot ---------
initTables();
initInteractions();
setTimeout(() => {
  renderChartsFor('dashboard');
  if (window.lucide) lucide.createIcons();
}, 50);
