/* interactions-panels.js — 交互逻辑（引导 / 关于 / 骨架屏）（v1.8.225 自单文件拆分） */
'use strict';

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
