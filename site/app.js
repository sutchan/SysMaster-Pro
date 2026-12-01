/* ============================================================
   SysMaster-Pro 介绍页 · 交互脚本（无外部依赖）
   - Lucide 风格图标注册表
   - 主题切换（持久化）
   - 移动端菜单（含 aria-expanded / aria-controls）
   - 滚动揭示（IntersectionObserver）
   - 中/英 i18n 切换（data-i18n 文案字典内联）
   ============================================================ */
(function () {
  'use strict';

  /* 当前应用版本（权威源 Cargo.toml） */
  var APP_VERSION = '1.8.221';
  var REPO = 'https://github.com/sutchan/SysMaster-Pro';

  /* ===== Lucide 风格图标注册表（内联 SVG 路径） ===== */
  var ICONS = {
    sun:'<circle cx="12" cy="12" r="4"/><path d="M12 2v2"/><path d="M12 20v2"/><path d="m4.93 4.93 1.41 1.41"/><path d="m17.66 17.66 1.41 1.41"/><path d="M2 12h2"/><path d="M20 12h2"/><path d="m6.34 17.66-1.41 1.41"/><path d="m19.07 4.93-1.41 1.41"/>',
    moon:'<path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/>',
    download:'<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" x2="12" y1="15" y2="3"/>',
    github:'<path d="M15 22v-4a4.8 4.8 0 0 0-1-3.5c3 0 6-2 6-5.5.08-1.25-.27-2.48-1-3.5.28-1.15.28-2.35 0-3.5 0 0-1 0-3 1.5-2.64-.5-5.36-.5-8 0C6 2 5 2 5 2c-.3 1.15-.3 2.35 0 3.5A5.4 5.4 0 0 0 4 9c0 3.5 3 5.5 6 5.5-.39.49-.68 1.05-.85 1.65-.17.6-.22 1.23-.15 1.85v4"/><path d="M9 18c-4.51 2-5-2-7-2"/>',
    sparkles:'<path d="M9.94 15.5A2 2 0 0 0 8.5 14.06l-6.14-1.58a.5.5 0 0 1 0-.96L8.5 9.94A2 2 0 0 0 9.94 8.5l1.58-6.14a.5.5 0 0 1 .96 0L14.06 8.5A2 2 0 0 0 15.5 9.94l6.14 1.58a.5.5 0 0 1 0 .96L15.5 14.06a2 2 0 0 0-1.44 1.44l-1.58 6.14a.5.5 0 0 1-.96 0z"/><path d="M20 3v4"/><path d="M22 5h-4"/><path d="M4 17v2"/><path d="M5 18H3"/>',
    monitor:'<rect width="20" height="14" x="2" y="3" rx="2"/><line x1="8" x2="16" y1="21" y2="21"/><line x1="12" x2="12" y1="17" y2="21"/>',
    tag:'<path d="M12.59 2.59A2 2 0 0 0 11.17 2H4a2 2 0 0 0-2 2v7.17a2 2 0 0 0 .59 1.42l8.41 8.41a2 2 0 0 0 2.83 0l7.17-7.17a2 2 0 0 0 0-2.83z"/><circle cx="7" cy="7" r="1.2" fill="currentColor"/>',
    'shield-check':'<path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/><path d="m9 12 2 2 4-4"/>',
    cpu:'<rect width="16" height="16" x="4" y="4" rx="2"/><rect width="6" height="6" x="9" y="9" rx="1"/><path d="M15 2v2"/><path d="M15 20v2"/><path d="M2 15h2"/><path d="M2 9h2"/><path d="M20 15h2"/><path d="M20 9h2"/><path d="M9 2v2"/><path d="M9 20v2"/>',
    'memory-stick':'<path d="M6 19v-3"/><path d="M10 19v-3"/><path d="M14 19v-3"/><path d="M18 19v-3"/><path d="M8 11V9"/><path d="M16 11V9"/><path d="M12 11V9"/><path d="M2 15h20"/><path d="M3 7a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v2a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>',
    'hard-drive':'<line x1="22" x2="2" y1="12" y2="12"/><path d="M5.45 5.11 2 12v6a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-6l-3.45-6.89A2 2 0 0 0 16.76 4H7.24a2 2 0 0 0-1.79 1.11z"/><line x1="6" x2="6.01" y1="16" y2="16"/><line x1="10" x2="10.01" y1="16" y2="16"/>',
    network:'<rect x="16" y="16" width="6" height="6" rx="1"/><rect x="2" y="16" width="6" height="6" rx="1"/><rect x="9" y="2" width="6" height="6" rx="1"/><path d="M5 16v-3a1 1 0 0 1 1-1h12a1 1 0 0 1 1 1v3"/><path d="M12 12V8"/>',
    activity:'<path d="M22 12h-4l-3 9L9 3l-3 9H2"/>',
    zap:'<polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/>',
    binary:'<rect x="3" y="3" width="6" height="6" rx="1"/><rect x="15" y="3" width="6" height="6" rx="1"/><rect x="3" y="15" width="6" height="6" rx="1"/><path d="M18 15h3v3h-3z"/><path d="M18 18h3v3h-3z" stroke="currentColor" fill="none"/><path d="M6 18v3"/><path d="M9 18v3"/>',
    'scroll-text':'<path d="M15 12h-5"/><path d="M15 8h-5"/><path d="M19 17V5a2 2 0 0 0-2-2H4"/><path d="M8 21h11a2 2 0 0 0 2-2v-1"/>',
    'sliders-horizontal':'<line x1="21" x2="14" y1="4" y2="4"/><line x1="10" x2="3" y1="4" y2="4"/><line x1="21" x2="12" y1="12" y2="12"/><line x1="8" x2="3" y1="12" y2="12"/><line x1="21" x2="16" y1="20" y2="20"/><line x1="12" x2="3" y1="20" y2="20"/><line x1="14" x2="14" y1="2" y2="6"/><line x1="8" x2="8" y1="10" y2="14"/><line x1="16" x2="16" y1="18" y2="22"/>',
    gauge:'<path d="m12 14 4-4"/><path d="M3.34 19a10 10 0 1 1 17.32 0"/>',
    'trash-2':'<path d="M3 6h18"/><path d="M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6"/><path d="M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2"/><line x1="10" x2="10" y1="11" y2="17"/><line x1="14" x2="14" y1="11" y2="17"/>',
    lock:'<rect width="18" height="11" x="3" y="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>',
    rocket:'<path d="M4.5 16.5c-1.5 1.26-2 5-2 5s3.74-.5 5-2c.71-.84.7-2.13-.09-2.91a2.18 2.18 0 0 0-2.91-.09z"/><path d="m12 15-3-3a22 22 0 0 1 2-3.95A12.88 12.88 0 0 1 22 2c0 2.72-.78 7.5-6 11a22.35 22.35 0 0 1-4 2z"/><path d="M9 12H4s.55-3.03 2-4c1.62-1.08 5 0 5 0"/><path d="M12 15v5s3.03-.55 4-2c1.08-1.62 0-5 0-5"/>',
    'chevron-down':'<path d="m6 9 6 6 6-6"/>',
    menu:'<line x1="4" x2="20" y1="12" y2="12"/><line x1="4" x2="20" y1="6" y2="6"/><line x1="4" x2="20" y1="18" y2="18"/>'
  };

  /* ===== 渲染图标 ===== */
  function renderIcons() {
    document.querySelectorAll('[data-icon]').forEach(function (el) {
      var n = el.getAttribute('data-icon');
      var p = ICONS[n];
      if (!p) return;
      // 第 88 轮审查：弃用 innerHTML sink（即便内容为静态图标表），
      // 改用 DOMParser 构造 SVG 节点后 appendChild，静态 sink 清零。
      var doc = new DOMParser().parseFromString(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true">' + p + '</svg>',
        'image/svg+xml'
      );
      var svg = doc.documentElement;
      if (!svg || svg.nodeName.toLowerCase() !== 'svg') return;
      el.textContent = '';
      el.appendChild(svg);
    });
  }

  /* ===== i18n 字典 ===== */
  var I18N = {
    zh: {
      'nav.features': '功能',
      'nav.highlights': '亮点',
      'nav.requirements': '系统要求',
      'nav.faq': '常见问题',
      'hero.title.1': '让 Windows 系统',
      'hero.title.2': '更高效、更稳定',
      'hero.sub': 'SysMaster-Pro 是纯 Rust（Iced）开发的 Windows 系统优化工具，实时概览 CPU、内存、磁盘、网络等资源，并提供内存释放、临时文件与缓存清理、启动项管理及优化快捷动作，支持简单版 / 专家版双界面；当前处于重构开发阶段。',
      'hero.cta.download': '查看源码',
      'hero.devnote': '当前为主线开发版本（v1.8.221-dev），暂未提供安装包；可按 README 从源码构建运行（cargo run -p sm-ui）。',
      'badge.win': 'Windows 10 / 11',
      'badge.mit': 'GPL-2.0 开源',
      'badge.wip': '开发中 WIP',
      'tag.live': '已支持',
      'tag.partial': '部分可用',
      'tag.planned': '规划中',
      'features.head.eyebrow': '功能全景',
      'features.head.title': '能力现状与规划方向',
      'features.head.desc': '绿色为已支持、蓝色为部分可用、橙色为规划中；功能清单以源码与 docs/tasks.md 为准。',
      'f.perf.title': '性能监控',
      'f.perf.desc': '实时概览 CPU、内存、磁盘与网络占用；趋势图表、阈值告警与分析报告为规划方向。',
      'f.clean.title': '系统清理',
      'f.clean.desc': '一键释放内存，清理临时文件、缓存与垃圾文件（回收站软删除）；自定义规则与定时自动清理规划中。',
      'f.proc.title': '启动项管理',
      'f.proc.desc': '管理开机自启程序（启用 / 禁用三态 + 二次确认），加快启动；运行进程列表与结束功能规划中。',
      'f.disk.title': '磁盘管理',
      'f.disk.desc': '扫描并清理 C 盘临时垃圾、展示磁盘占用；重复文件查找规划中。',
      'f.net.title': '网络监控',
      'f.net.desc': '概览实时上下行网速；连接明细、按应用流量分布与网络诊断规划中。',
      'f.opt.title': '系统优化',
      'f.opt.desc': '提供内存释放、C 盘清理等一键快捷动作与状态快照；服务 / 虚拟内存深度调优规划中。',
      'f.log.title': '日志管理',
      'f.log.desc': '规划中：查看、筛选与导出系统操作日志，便于排查问题。',
      'f.dual.title': '双界面模式',
      'f.dual.desc': '简单版 / 专家版可在顶栏切换；界面偏好持久化保存规划中。',
      'f.sched.title': '定时维护',
      'f.sched.desc': '规划中：周期性自动扫描、清理与健康检查，按计划保持系统状态。',
      'highlights.head.eyebrow': '为何选择',
      'highlights.head.title': '为效率而设计的细节',
      'highlights.head.desc': '既要强大的优化能力，也要安全与好用。',
      'h.one.title': '一键优化',
      'h.one.desc': '聚合内存释放、C 盘清理等高频优化动作，一键执行，无需逐项操作。',
      'h.smart.title': '安全清理',
      'h.smart.desc': '自动识别可清理的临时与缓存文件，安全释放磁盘空间，软删除可从回收站恢复。',
      'h.monitor.title': '实时监控',
      'h.monitor.desc': '持续监控系统状态，及时发现并处理异常与瓶颈。',
      'h.safe.title': '删除安全',
      'h.safe.desc': '清理文件先入回收站（软删除），误删可从回收站恢复。',
      'req.head.eyebrow': '系统要求',
      'req.head.title': '运行环境',
      'req.head.desc': '轻量、无负担，主流 Windows 设备均可流畅运行。',
      'r.os.k': '操作系统',
      'r.os.v': 'Windows 10 / 11 (64 位)',
      'r.ram.k': '内存',
      'r.ram.v': '至少 4 GB RAM',
      'r.disk.k': '磁盘空间',
      'r.disk.v': '至少 100 MB 可用',
      'r.cpu.k': '处理器',
      'r.cpu.v': '支持 SSE2 指令集',
      'faq.head.eyebrow': '常见问题',
      'faq.head.title': '你可能想知道',
      'faq.q1': '内存清理安全吗？',
      'faq.a1': '是的。内存清理仅释放已分配但可回收的内存，不会影响正在运行的程序。',
      'faq.q2': '现在可以直接下载安装吗？',
      'faq.a2': '暂未提供稳定安装包：当前为主线开发版本 v1.8.221-dev，历史 Releases 为旧 Flutter 产物、与当前 Rust 主线不兼容。请从源码构建运行（cargo run -p sm-ui），稳定版将在功能与 CI 达标后发布。',
      'faq.q3': '如何禁用开机自启动？',
      'faq.a3': '在「启动项管理」页面找到要禁用的程序，将开关关闭即可，可显著加快启动速度。',
      'faq.q4': '误删了文件怎么办？',
      'faq.a4': '清理功能删除的文件会先移入 Windows 回收站（软删除），可从回收站恢复；也可在「C 盘清理」中主动清空回收站。',
      'foot.tagline': 'Windows 系统性能优化工具，让系统更高效、更稳定。',
      'foot.col1': '仓库',
      'foot.col2': '帮助',
      'foot.download': '浏览源码',
      'foot.req': '系统要求',
      'foot.faq': '常见问题',
      'foot.issue': '问题反馈',
      'foot.copyright': '© 2026 SysMaster-Pro · 基于 GPL-2.0 许可证开源',
      'foot.star': 'Star on GitHub',
      'lang.toggle': '繁體'
    },
    en: {
      'nav.features': 'Features',
      'nav.highlights': 'Highlights',
      'nav.requirements': 'Requirements',
      'nav.faq': 'FAQ',
      'hero.title.1': 'Make Windows',
      'hero.title.2': 'faster and steadier',
      'hero.sub': 'SysMaster-Pro is a pure-Rust (Iced) Windows optimizer that gives a live overview of CPU, memory, disk and network, and provides memory release, temp/cache cleanup, startup management and quick optimization actions, with Simple / Expert dual interfaces; currently under refactoring.',
      'hero.cta.download': 'View Source',
      'hero.devnote': 'Mainline dev build (v1.8.221-dev); no installer yet. Build from source with cargo run -p sm-ui (see README).',
      'badge.win': 'Windows 10 / 11',
      'badge.mit': 'GPL-2.0 License',
      'badge.wip': 'WIP · In Dev',
      'tag.live': 'Supported',
      'tag.partial': 'Partial',
      'tag.planned': 'Planned',
      'features.head.eyebrow': 'Feature Landscape',
      'features.head.title': 'What exists today and what is planned',
      'features.head.desc': 'Green = supported, blue = partial, orange = planned. The authoritative feature list lives in source and docs/tasks.md.',
      'f.perf.title': 'Performance Monitor',
      'f.perf.desc': 'Live overview of CPU, memory, disk and network usage; trend charts, threshold alerts and reports are planned.',
      'f.clean.title': 'System Cleaner',
      'f.clean.desc': 'One-click memory release; cleans temp files, caches and junk (soft-deleted to Recycle Bin); custom rules and scheduled auto-cleanup planned.',
      'f.proc.title': 'Startup Manager',
      'f.proc.desc': 'Manage startup apps (three-state toggles with confirmation) to speed up boot; process list and end-process are planned.',
      'f.disk.title': 'Disk Manager',
      'f.disk.desc': 'Scans and cleans C: junk and shows disk usage; duplicate-file finder is planned.',
      'f.net.title': 'Network Monitor',
      'f.net.desc': 'Shows a live up/down speed overview; connection details, per-app traffic and diagnostics are planned.',
      'f.opt.title': 'System Optimizer',
      'f.opt.desc': 'One-click quick actions such as memory release and C: cleanup with a state snapshot; deep service/virtual-memory tuning planned.',
      'f.log.title': 'Log Manager',
      'f.log.desc': 'Planned: view, filter and export system operation logs for troubleshooting.',
      'f.dual.title': 'Dual Interface',
      'f.dual.desc': 'Simple / Expert switchable from the top bar; persisting preferences is planned.',
      'f.sched.title': 'Scheduled Care',
      'f.sched.desc': 'Planned: periodic auto scan, cleanup and health checks on a schedule.',
      'highlights.head.eyebrow': 'Why Choose',
      'highlights.head.title': 'Details built for efficiency',
      'highlights.head.desc': 'Powerful optimization, yet safe and easy to use.',
      'h.one.title': 'One-click Optimize',
      'h.one.desc': 'Bundles frequent actions such as memory release and C: cleanup into one click.',
      'h.smart.title': 'Safe Cleanup',
      'h.smart.desc': 'Auto-detects cleanable temp/cache files and frees space safely; soft-deleted and recoverable from the Recycle Bin.',
      'h.monitor.title': 'Real-time Monitor',
      'h.monitor.desc': 'Continuously watch system status, catch anomalies and bottlenecks early.',
      'h.safe.title': 'Safe Deletion',
      'h.safe.desc': 'Cleaned files go to Recycle Bin (soft delete) first — recoverable if mistaken.',
      'req.head.eyebrow': 'Requirements',
      'req.head.title': 'Runtime environment',
      'req.head.desc': 'Lightweight and easy — runs smoothly on mainstream Windows devices.',
      'r.os.k': 'OS',
      'r.os.v': 'Windows 10 / 11 (64-bit)',
      'r.ram.k': 'Memory',
      'r.ram.v': 'At least 4 GB RAM',
      'r.disk.k': 'Disk',
      'r.disk.v': 'At least 100 MB free',
      'r.cpu.k': 'CPU',
      'r.cpu.v': 'SSE2 capable',
      'faq.head.eyebrow': 'FAQ',
      'faq.head.title': 'What you may want to know',
      'faq.q1': 'Is memory cleanup safe?',
      'faq.a1': 'Yes. It only frees allocated-but-reclaimable memory and never affects running programs.',
      'faq.q2': 'Is a ready-to-run installer available now?',
      'faq.a2': 'No stable installer yet: this is the v1.8.221-dev mainline, and historical releases are legacy Flutter builds incompatible with the current Rust code. Build from source with cargo run -p sm-ui; a stable release follows feature and CI readiness.',
      'faq.q3': 'How to disable startup items?',
      'faq.a3': 'In the Startup Manager page, turn off the switch for the program you want — this noticeably speeds up boot.',
      'faq.q4': 'Deleted a file by mistake?',
      'faq.a4': 'Cleaned files go to the Windows Recycle Bin (soft delete) first and can be restored; you can also empty the bin in C Drive Cleaner.',
      'foot.tagline': 'A Windows performance optimizer — faster and steadier systems.',
      'foot.col1': 'Repository',
      'foot.col2': 'Help',
      'foot.download': 'Browse Source',
      'foot.req': 'Requirements',
      'foot.faq': 'FAQ',
      'foot.issue': 'Feedback',
      'foot.copyright': '© 2026 SysMaster-Pro · GPL-2.0 Licensed',
      'foot.star': 'Star on GitHub',
      'lang.toggle': '簡'
    },
    'zh-TW': {
      'nav.features': '功能',
      'nav.highlights': '特色',
      'nav.requirements': '系統需求',
      'nav.faq': '常見問題',
      'hero.title.1': '讓 Windows 系統',
      'hero.title.2': '更高效、更穩定',
      'hero.sub': 'SysMaster-Pro 是以純 Rust（Iced）開發的 Windows 系統最佳化工具，即時概覽 CPU、記憶體、磁碟、網路等資源，並提供記憶體釋放、暫存檔與快取清理、啟動項管理與最佳化快捷動作，支援簡易版 / 專家版雙介面；目前處於重構開發階段。',
      'hero.cta.download': '檢視原始碼',
      'hero.devnote': '目前為主線開發版本（v1.8.221-dev），尚未提供安裝檔；可依照 README 從原始碼建置執行（cargo run -p sm-ui）。',
      'badge.win': 'Windows 10 / 11',
      'badge.mit': 'GPL-2.0 開源',
      'badge.wip': '開發中 WIP',
      'tag.live': '已支援',
      'tag.partial': '部分可用',
      'tag.planned': '規劃中',
      'features.head.eyebrow': '功能全景',
      'features.head.title': '能力現狀與規劃方向',
      'features.head.desc': '綠色為已支援、藍色為部分可用、橙色為規劃中；功能清單以原始碼與 docs/tasks.md 為準。',
      'f.perf.title': '效能監控',
      'f.perf.desc': '即時概覽 CPU、記憶體、磁碟與網路佔用；趨勢圖表、閾值告警與分析報告為規劃方向。',
      'f.clean.title': '系統清理',
      'f.clean.desc': '一鍵釋放記憶體，清理暫存檔、快取與垃圾檔案（資源回收筒軟刪除）；自訂規則與排程自動清理規劃中。',
      'f.proc.title': '啟動項管理',
      'f.proc.desc': '管理開機自啟程式（啟用 / 停用三態 + 二次確認），加快啟動；進階程序管理可在專家版使用。',
      'f.disk.title': '磁碟管理',
      'f.disk.desc': '掃描並清理 C 槽暫存垃圾、展示磁碟佔用（軟刪除可復原）；重複檔案查找規劃中。',
      'f.net.title': '網路監控',
      'f.net.desc': '概覽即時上下行網速；連線明細、依程序流量分佈與網路診斷規劃中。',
      'f.opt.title': '系統最佳化',
      'f.opt.desc': '提供記憶體釋放、C 槽清理等一鍵快捷動作與狀態快照；服務 / 虛擬記憶體深度調校規劃中。',
      'f.log.title': '日誌管理',
      'f.log.desc': '檢視、篩選與匯出系統操作日誌（日誌檔讀取部分接入），便於排查問題。',
      'f.dual.title': '雙介面模式',
      'f.dual.desc': '簡易版 / 專家版可在頂欄切換，介面偏好跨重啟持久化保存。',
      'f.sched.title': '排程維護',
      'f.sched.desc': '週期性自動掃描、清理與健康檢查（維護動作已落地，閒置排程規劃中）。',
      'highlights.head.eyebrow': '為何選擇',
      'highlights.head.title': '為效率而設計的細節',
      'highlights.head.desc': '既要強大的最佳化能力，也要安全與好用。',
      'h.one.title': '一鍵最佳化',
      'h.one.desc': '彙整記憶體釋放、C 槽清理等高頻最佳化動作，一鍵執行，無須逐項操作。',
      'h.smart.title': '安全清理',
      'h.smart.desc': '自動識別可清理的暫存與快取檔案，安全釋放磁碟空間，軟刪除可從資源回收筒復原。',
      'h.monitor.title': '即時監控',
      'h.monitor.desc': '持續監控系統狀態，及時發現並處理異常與瓶頸。',
      'h.safe.title': '刪除安全',
      'h.safe.desc': '清理檔案先移入資源回收筒（軟刪除），誤刪可從資源回收筒復原。',
      'req.head.eyebrow': '系統需求',
      'req.head.title': '執行環境',
      'req.head.desc': '輕量、無負擔，主流 Windows 裝置皆可流暢執行。',
      'r.os.k': '作業系統',
      'r.os.v': 'Windows 10 / 11 (64 位元)',
      'r.ram.k': '記憶體',
      'r.ram.v': '至少 4 GB RAM',
      'r.disk.k': '磁碟空間',
      'r.disk.v': '至少 100 MB 可用',
      'r.cpu.k': '處理器',
      'r.cpu.v': '支援 SSE2 指令集',
      'faq.head.eyebrow': '常見問題',
      'faq.head.title': '你可能想知道',
      'faq.q1': '記憶體清理安全嗎？',
      'faq.a1': '是的。記憶體清理僅釋放已配置但可回收的記憶體，不會影響正在執行的程式。',
      'faq.q2': '現在可以直接下載安裝嗎？',
      'faq.a2': '尚無穩定安裝檔：目前為主線開發版本 v1.8.221-dev，歷史 Releases 為舊 Flutter 產物、與當前 Rust 主線不相容。請從原始碼建置執行（cargo run -p sm-ui），穩定版將在功能與 CI 達標後釋出。',
      'faq.q3': '如何停用開機自啟？',
      'faq.a3': '在「啟動項管理」頁面找到要停用的程式，將開關關閉即可，可顯著加快啟動速度。',
      'faq.q4': '誤刪了檔案怎麼辦？',
      'faq.a4': '清理功能刪除的檔案會先移入 Windows 資源回收筒（軟刪除），可從資源回收筒復原；也可在「C 槽清理」中主動清空資源回收筒。',
      'foot.tagline': 'Windows 系統效能最佳化工具，讓系統更高效、更穩定。',
      'foot.col1': '倉庫',
      'foot.col2': '協助',
      'foot.download': '瀏覽原始碼',
      'foot.req': '系統需求',
      'foot.faq': '常見問題',
      'foot.issue': '問題回報',
      'foot.copyright': '© 2026 SysMaster-Pro · 基於 GPL-2.0 授權開源',
      'foot.star': '在 GitHub 上 Star',
      'lang.toggle': 'EN'
    }
  };

  var doc = document;
  var root = doc.documentElement;

  /* ===== 应用语言 ===== */
  function applyLang(lang) {
    var dict = I18N[lang] || I18N.zh;
    doc.querySelectorAll('[data-i18n]').forEach(function (el) {
      var key = el.getAttribute('data-i18n');
      if (dict[key] != null) el.textContent = dict[key];
    });
    // 版本号徽章（独立注入）
    var vEl = doc.getElementById('versionBadge');
    if (vEl) vEl.textContent = 'v' + APP_VERSION;
    root.setAttribute('lang', lang === 'en' ? 'en' : (lang === 'zh-TW' ? 'zh-Hant' : 'zh-CN'));
    var lt = doc.getElementById('langToggle');
    if (lt) lt.textContent = dict['lang.toggle'];
    try { localStorage.setItem('smp-lang', lang); } catch (e) {}
  }

  /* ===== 主题切换 ===== */
  function setupTheme() {
    var tToggle = doc.getElementById('themeToggle');
    if (!tToggle) return;
    var iSun = tToggle.querySelector('[data-icon="sun"]');
    var iMoon = tToggle.querySelector('[data-icon="moon"]');
    function applyTheme(t) {
      root.setAttribute('data-theme', t);
      var dark = t === 'dark';
      if (iSun) iSun.style.display = dark ? 'none' : '';
      if (iMoon) iMoon.style.display = dark ? '' : 'none';
      try { localStorage.setItem('smp-theme', t); } catch (e) {}
    }
    var t = 'light';
    try { t = localStorage.getItem('smp-theme') || 'light'; } catch (e) {}
    if (window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches && !localStorage.getItem('smp-theme')) t = 'dark';
    applyTheme(t);
    tToggle.addEventListener('click', function () {
      applyTheme(root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark');
    });
  }

  /* ===== 移动端菜单（含 aria） ===== */
  function setupMenu() {
    var navToggle = doc.getElementById('navToggle');
    var navLinks = doc.getElementById('navLinks');
    if (!navToggle || !navLinks) return;
    navToggle.setAttribute('aria-controls', 'navLinks');
    navToggle.setAttribute('aria-expanded', 'false');
    navToggle.addEventListener('click', function () {
      var open = navLinks.classList.toggle('open');
      navToggle.setAttribute('aria-expanded', open ? 'true' : 'false');
      navToggle.setAttribute('aria-label', open ? '关闭菜单' : '打开菜单');
    });
    navLinks.querySelectorAll('a').forEach(function (a) {
      a.addEventListener('click', function () {
        navLinks.classList.remove('open');
        navToggle.setAttribute('aria-expanded', 'false');
        navToggle.setAttribute('aria-label', '打开菜单');
      });
    });
  }

  /* ===== 滚动揭示 ===== */
  function setupReveal() {
    if (!('IntersectionObserver' in window)) {
      doc.querySelectorAll('.reveal').forEach(function (el) { el.classList.add('in'); });
      return;
    }
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); }
      });
    }, { threshold: 0.12 });
    doc.querySelectorAll('.reveal').forEach(function (el) { io.observe(el); });
  }

  /* ===== 语言切换按钮 ===== */
  function setupLang() {
    var lt = doc.getElementById('langToggle');
    if (!lt) return;
    // 三语循环：简体中文 → 繁體中文 → English（全局语言优先级规范）
    var ORDER = ['zh', 'zh-TW', 'en'];
    lt.addEventListener('click', function () {
      var curAttr = root.getAttribute('lang');
      var cur = curAttr === 'zh-Hant' ? 'zh-TW' : (curAttr === 'en' ? 'en' : 'zh');
      var idx = ORDER.indexOf(cur);
      if (idx < 0) idx = 0;
      applyLang(ORDER[(idx + 1) % ORDER.length]);
    });
  }

  /* ===== 初始化 ===== */
  function init() {
    renderIcons();
    setupTheme();
    setupMenu();
    setupReveal();
    setupLang();
    var lang = 'zh';
    try { lang = localStorage.getItem('smp-lang') || 'zh'; } catch (e) {}
    applyLang(lang);
  }

  if (doc.readyState === 'loading') doc.addEventListener('DOMContentLoaded', init);
  else init();
})();
