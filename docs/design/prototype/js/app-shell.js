/* ============================================================
   SysMaster-Pro 原型 — 应用外壳 (App Shell)
   path: docs/design/prototype/js/app.js  v1.8.207
   Windows 桌面应用外壳：标题栏 / 主题切换 / 界面模式(简单/专家) /
   导航面板折叠 / 屏幕切换 / 窗口控制(demo) / Toast / 全局快捷键
   ============================================================ */
'use strict';

// 单一版本源（E1）：所有界面版本号由此注入，避免各文件头版本漂移
const APP_VERSION = '1.8.225';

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

