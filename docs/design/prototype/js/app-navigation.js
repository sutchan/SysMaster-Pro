/* app-navigation.js — 应用外壳（导航折叠 / 屏幕切换 / 指标活数据）（v1.8.225 自单文件拆分） */
'use strict';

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

