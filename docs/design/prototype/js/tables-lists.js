/* tables-lists.js — 表格与列表渲染（列表区块）（v1.8.225 自 tables.js 拆分） */
'use strict';

// 启动项表
function renderStartupTable() {
  const body = document.getElementById('startupBody');
  // D3：统计卡片由真实数据派生，保证与列表自洽
  const enabled = MOCK_STARTUPS.filter(s => s[4]).length;
  const disabled = MOCK_STARTUPS.filter(s => !s[4]).length;
  const suggest = MOCK_STARTUPS.filter(s => s[5]).length;
  const setStat = (id, v) => { const el = document.getElementById(id); if (el) el.textContent = v; };
  setStat('startupEnabled', enabled);
  setStat('startupDisabled', disabled);
  setStat('startupSuggest', suggest);
  setStat('startupBadge', suggest);
  if (!body) return;
  MOCK_STARTUPS.forEach(s => {
    const tr = document.createElement('tr');
    tr.innerHTML = '<td><div class="flex items-center gap-2.5"><div class="w-7 h-7 rounded-md grid place-items-center bg-primary/10 text-primary"><i data-lucide="' + s[6] + '" style="width:14px;height:14px;"></i></div><div><div class="text-sm font-medium">' + s[0] + '</div><div class="text-[11px] text-muted-foreground">路径: C:\\Program Files\\…</div></div></div></td>' +
      '<td class="hidden md:table-cell text-sm text-muted-foreground">' + s[1] + '</td>' +
      '<td class="text-right text-sm font-medium">' + s[2] + '</td>' +
      '<td class="text-right hidden lg:table-cell"><span class="badge ' + (s[3] === '高' ? 'badge-destructive' : s[3] === '中' ? 'badge-warning' : 'badge-success') + '">' + s[3] + '</span></td>' +
      '<td class="text-right"><label class="switch"><input type="checkbox" ' + (s[4] ? 'checked' : '') + (s[5] ? '' : ' disabled') + ' /><div class="switch-slider"></div></label></td>' +
      '<td class="text-right text-xs">' + (s[5] ? '<span class="text-muted-foreground">可选禁用</span>' : '<span class="text-success font-medium">保持启用</span>') + '</td>';
    body.appendChild(tr);
  });
}

// 网络连接表
function renderNetworkTable() {
  const body = document.getElementById('netBody');
  if (!body) return;
  MOCK_NET_CONNECTIONS.forEach(n => {
    const tr = document.createElement('tr');
    tr.innerHTML = '<td><div class="flex items-center gap-2 text-sm font-medium">' + n[0] + '</div></td>' +
      '<td class="text-xs"><span class="badge badge-default">' + n[1] + '</span></td>' +
      '<td class="text-xs font-mono text-muted-foreground">' + n[2] + '</td>' +
      '<td class="text-xs font-mono text-muted-foreground">' + n[3] + '</td>' +
      '<td class="text-right text-sm">' + n[4] + ' KB/s</td>' +
      '<td class="text-right text-sm">' + n[5] + ' KB/s</td>';
    body.appendChild(tr);
  });
}

// 计划任务
function renderSchedules() {
  const body = document.getElementById('scheduleBody');
  if (!body) return;
  MOCK_SCHEDULES.forEach(s => {
    const el = document.createElement('div');
    el.className = 'flex flex-col md:flex-row md:items-center gap-3 p-4 rounded-lg border border-border hover:bg-accent/40 transition-colors';
    el.innerHTML = '<div class="w-9 h-9 rounded-lg grid place-items-center bg-' + s[4] + '/10 text-' + s[4] + '"><i data-lucide="' + s[5] + '" style="width:16px;height:16px;"></i></div>' +
      '<div class="flex-1 min-w-0"><div class="font-semibold text-sm">' + s[0] + '</div><div class="text-xs text-muted-foreground">' + s[1] + ' · 下次执行: 今天 02:00 · 已连续成功 ' + s[3] + ' 次</div></div>' +
      '<div class="flex items-center gap-2"><span class="badge badge-' + (s[2] === '已启用' ? 'success' : 'default') + '">' + s[2] + '</span><label class="switch"><input type="checkbox" ' + (s[2] === '已启用' ? 'checked' : '') + ' /><div class="switch-slider"></div></label><button class="btn btn-ghost btn-sm focus-ring" onclick="toast(\'编辑任务：' + s[0] + '（演示）\')"><i data-lucide="settings" style="width:14px;height:14px;"></i></button></div>';
    body.appendChild(el);
  });
}

// 维护任务
function renderMaintenance() {
  const body = document.getElementById('maintenanceBody');
  if (!body) return;
  MOCK_MAINTENANCE.forEach(m => {
    const el = document.createElement('div');
    el.className = 'card p-5 card-hover';
    el.innerHTML = '<div class="flex items-start justify-between"><div class="w-9 h-9 rounded-lg grid place-items-center bg-' + m[4] + '/10 text-' + m[4] + '"><i data-lucide="' + m[3] + '" style="width:16px;height:16px;"></i></div><button class="btn btn-primary btn-sm focus-ring" onclick="execMaintenance(\'' + m[0] + '\')">执行</button></div>' +
      '<div class="mt-3 font-semibold text-sm">' + m[0] + '</div><div class="text-xs text-muted-foreground mt-1 leading-relaxed">' + m[1] + '</div>' +
      '<div class="mt-4 text-xs text-muted-foreground">' + m[2] + '</div>';
    body.appendChild(el);
  });
}

// 日志
function renderLogs() {
  const body = document.getElementById('logBody');
  if (!body) return;
  const logIcon = lvl => ({ info: 'info', success: 'check-circle-2', warning: 'alert-triangle', error: 'octagon-alert' })[lvl] || 'info';
  const logColor = lvl => ({ info: 'info', success: 'success', warning: 'warning', error: 'destructive' })[lvl] || 'primary';
  MOCK_LOGS.forEach(l => {
    const el = document.createElement('div');
    el.className = 'flex items-start gap-3 px-5 py-3 hover:bg-accent/40 transition-colors';
    el.innerHTML = '<i data-lucide="' + logIcon(l[0]) + '" style="width:16px;height:16px;color:hsl(var(--' + logColor(l[0]) + ')); margin-top:3px; flex-shrink:0;"></i>' +
      '<span class="font-mono text-xs text-muted-foreground min-w-[70px]">' + l[1] + '</span>' +
      '<span class="badge badge-' + logColor(l[0]) + '" style="margin-right:8px; white-space:nowrap;">' + l[0].toUpperCase() + '</span>' +
      '<span class="badge badge-default hidden md:inline-flex" style="margin-right:8px;">' + l[3] + '</span>' +
      '<span class="text-sm flex-1">' + l[2] + '</span>';
    body.appendChild(el);
  });
}

// 设置分组
function renderSettings() {
  const body = document.getElementById('settingsBody');
  if (!body) return;
  MOCK_SETTINGS.forEach(g => {
    const card = document.createElement('div');
    card.className = 'card p-5';
    let inner = '<h3 class="font-semibold text-sm mb-4 flex items-center gap-2"><i data-lucide="sliders-horizontal" style="width:16px;height:16px;color:hsl(var(--primary));"></i>' + g[0] + '</h3><div class="divide-y divide-border">';
    g[1].forEach(([name, desc, checked]) => {
      const isExpertSwitch = name === '专家版界面';
      const isDarkSwitch = name === '深色模式';
      let initChecked;
      if (isExpertSwitch) initChecked = document.documentElement.getAttribute('data-ui-mode') === 'expert';
      else if (isDarkSwitch) initChecked = isDarkTheme(); // B6：按真实主题回填，避免状态失真
      else initChecked = !!checked;
      const settingKey = isExpertSwitch ? 'ui-mode' : (isDarkSwitch ? 'dark-mode' : '');
      inner += '<div class="flex items-start justify-between py-3"><div class="pr-4"><div class="text-sm font-medium">' + name + '</div><div class="text-xs text-muted-foreground mt-1 leading-relaxed">' + desc + '</div></div><label class="switch"><input type="checkbox" data-setting="' + settingKey + '" ' + (initChecked ? 'checked' : '') + ' /><div class="switch-slider"></div></label></div>';
    });
    inner += '</div>';
    card.innerHTML = inner;
    // 绑定"专家版界面"开关 → 切换 UI 模式
    const modeInput = card.querySelector('input[data-setting="ui-mode"]');
    if (modeInput) modeInput.addEventListener('change', () => {
      if (window.setUiMode) setUiMode(modeInput.checked ? 'expert' : 'simple');
    });
    // 绑定"深色模式"开关 → 应用/取消深色主题（B6）
    const darkInput = card.querySelector('input[data-setting="dark-mode"]');
    if (darkInput) darkInput.addEventListener('change', () => {
      const cur = document.documentElement.getAttribute('data-theme');
      const target = darkInput.checked ? (cur === 'contrast' ? 'contrast' : 'dark') : 'light';
      if (window.applyTheme) applyTheme(target);
    });
    body.appendChild(card);
  });
}

// 组件库：色彩令牌
function renderColorTokens() {
  const container = document.getElementById('colorTokens');
  if (!container) return;
  MOCK_PALETTE.forEach(([name, token, fallback]) => {
    const d = document.createElement('div');
    d.className = 'flex flex-col items-center gap-2 p-3 rounded-lg border border-border hover:bg-accent/40 transition-colors';
    d.innerHTML = '<div class="w-full h-14 rounded-lg border border-border" style="background:hsl(var(--' + token + '));"></div><div class="text-xs font-medium">' + name + '</div><div class="text-[10px] text-muted-foreground font-mono">--' + token + '</div>';
    container.appendChild(d);
  });
}

// 组件库：间距与圆角演示
function renderSpacingRadius() {
  const spacing = document.getElementById('spacingDemo');
  if (spacing) {
    [4, 8, 12, 16, 24, 32].forEach(n => {
      const d = document.createElement('div');
      d.className = 'flex flex-col items-center';
      d.innerHTML = '<div class="bg-primary rounded-md" style="width:' + n + 'px; height:' + n + 'px;"></div><div class="text-[10px] text-muted-foreground mt-1 font-mono">' + n + 'px</div>';
      spacing.appendChild(d);
    });
  }
  const radius = document.getElementById('radiusDemo');
  if (radius) {
    [0, 4, 8, 16].forEach(n => {
      const d = document.createElement('div');
      d.className = 'flex flex-col items-center';
      d.innerHTML = '<div class="w-full h-16 bg-primary/20 border border-border" style="border-radius:' + n + 'px;"></div><div class="text-[10px] text-muted-foreground mt-1 font-mono">radius ' + n + 'px</div>';
      radius.appendChild(d);
    });
  }
}

// 初始化所有表格/列表渲染
function initTables() {
  renderTopProcesses();
  renderProcessTable();
  renderStartupTable();
  renderNetworkTable();
  renderSchedules();
  renderMaintenance();
  renderLogs();
  renderSettings();
  renderColorTokens();
  renderSpacingRadius();
}
