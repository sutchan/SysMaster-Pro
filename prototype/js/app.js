/* ============================================================
   SysMaster-Pro 原型 — 应用外壳 (App Shell)
   path: prototype/js/app.js  v1.7.2
   主题切换 / 侧栏折叠 / 屏幕切换 / 移动端导航 / Toast /
   全局快捷键 / 状态刷新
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
}
applyTheme(localStorage.getItem('sm-theme') || 'light');
themeToggle && themeToggle.addEventListener('click', () => {
  const cur = document.documentElement.getAttribute('data-theme') === 'dark' ? 'dark' : 'light';
  const next = cur === 'dark' ? 'light' : 'dark';
  localStorage.setItem('sm-theme', next);
  applyTheme(next);
  if (window.lucide) lucide.createIcons();
});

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
