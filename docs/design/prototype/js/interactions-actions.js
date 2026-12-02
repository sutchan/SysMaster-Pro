/* interactions-actions.js — 交互逻辑（主 CTA / 优化流程）（v1.8.225 自单文件拆分） */
'use strict';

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

