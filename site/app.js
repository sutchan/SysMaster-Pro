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

  /* 当前应用版本（权威源 pubspec.yaml = 1.8.33） */
  var APP_VERSION = '1.8.33';
  var REPO = 'https://github.com/sutchan/SysMaster-Pro';

  /* ===== Lucide 风格图标注册表（内联 SVG 路径） ===== */
  var ICONS = {
    sun:'<circle cx="12" cy="12" r="4"/><path d="M12 2v2"/><path d="M12 20v2"/><path d="m4.93 4.93 1.41 1.41"/><path d="m17.66 17.66 1.41 1.41"/><path d="M2 12h2"/><path d="M20 12h2"/><path d="m6.34 17.66-1.41 1.41"/><path d="m19.07 4.93-1.41 1.41"/>',
    moon:'<path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/>',
    download:'<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" x2="12" y1="15" y2="3"/>',
    github:'<path d="M15 22v-4a4.8 4.8 0 0 0-1-3.5c3 0 6-2 6-5.5.08-1.25-.27-2.48-1-3.5.28-1.15.28-2.35 0-3.5 0 0-1 0-3 1.5-2.64-.5-5.36-.5-8 0C6 2 5 2 5 2c-.3 1.15-.3 2.35 0 3.5A5.4 5.4 0 0 0 4 9c0 3.5 3 5.5 6 5.5-.39.49-.68 1.05-.85 1.65-.17.6-.22 1.23-.15 1.85v4"/><path d="M9 18c-4.51 2-5-2-7-2"/>',
    sparkles:'<path d="M9.94 15.5A2 2 0 0 0 8.5 14.06l-6.14-1.58a.5.5 0 0 1 0-.96L8.5 9.94A2 2 0 0 0 9.94 8.5l1.58-6.14a.5.5 0 0 1 .96 0L14.06 8.5A2 2 0 0 0 15.5 9.94l6.14 1.58a.5.5 0 0 1 0 .96L15.5 14.06a2 2 0 0 0-1.44 1.44l-1.58 6.14a.5.5 0 0 1-.96 0z"/><path d="M20 3v4"/><path d="M22 5h-4"/><path d="M4 17v2"/><path d="M5 18H3"/>',
    monitor:'<rect width="20" height="14" x="2" y="3" rx="2"/><line x1="8" x2="16" y1="21" y2="21"/><line x1="12" x2="12" y1="17" y2="21"/>',
    layers:'<path d="m12.83 2.18a2 2 0 0 0-1.66 0L2.6 6.08a1 1 0 0 0 0 1.83l8.58 3.91a2 2 0 0 0 1.66 0l8.58-3.9a1 1 0 0 0 0-1.83Z"/><path d="m22 17.65-9.17 4.16a2 2 0 0 1-1.66 0L2 17.65"/><path d="m22 12.65-9.17 4.16a2 2 0 0 1-1.66 0L2 12.65"/>',
    tag:'<path d="M12.59 2.59A2 2 0 0 0 11.17 2H4a2 2 0 0 0-2 2v7.17a2 2 0 0 0 .59 1.42l8.41 8.41a2 2 0 0 0 2.83 0l7.17-7.17a2 2 0 0 0 0-2.83z"/><circle cx="7" cy="7" r="1.2" fill="currentColor"/>',
    globe:'<circle cx="12" cy="12" r="10"/><path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20"/><path d="M2 12h20"/>',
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
    'list-checks':'<path d="m3 17 2 2 4-4"/><path d="m3 7 2 2 4-4"/><path d="M13 6h8"/><path d="M13 12h8"/><path d="M13 18h8"/>',
    book:'<path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20"/>',
    'file-text':'<path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"/><path d="M14 2v4a2 2 0 0 0 2 2h4"/><path d="M16 13H8"/><path d="M16 17H8"/><path d="M10 9H8"/>',
    'alert-triangle':'<path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z"/><path d="M12 9v4"/><path d="M12 17h.01"/>',
    rocket:'<path d="M4.5 16.5c-1.5 1.26-2 5-2 5s3.74-.5 5-2c.71-.84.7-2.13-.09-2.91a2.18 2.18 0 0 0-2.91-.09z"/><path d="m12 15-3-3a22 22 0 0 1 2-3.95A12.88 12.88 0 0 1 22 2c0 2.72-.78 7.5-6 11a22.35 22.35 0 0 1-4 2z"/><path d="M9 12H4s.55-3.03 2-4c1.62-1.08 5 0 5 0"/><path d="M12 15v5s3.03-.55 4-2c1.08-1.62 0-5 0-5"/>',
    'external-link':'<path d="M15 3h6v6"/><path d="M10 14 21 3"/><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/>',
    'chevron-down':'<path d="m6 9 6 6 6-6"/>',
    'star':'<polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/>',
    menu:'<line x1="4" x2="20" y1="12" y2="12"/><line x1="4" x2="20" y1="6" y2="6"/><line x1="4" x2="20" y1="18" y2="18"/>',
    check:'<path d="M20 6 9 17l-5-5"/>'
  };

  /* ===== 渲染图标 ===== */
  function renderIcons() {
    document.querySelectorAll('[data-icon]').forEach(function (el) {
      var n = el.getAttribute('data-icon');
      var p = ICONS[n];
      if (!p) return;
      el.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true">' + p + '</svg>';
    });
  }

  /* ===== i18n 字典 ===== */
  var I18N = {
    zh: {
      'nav.features': '功能',
      'nav.highlights': '亮点',
      'nav.tech': '技术栈',
      'nav.docs': '文档',
      'nav.requirements': '系统要求',
      'nav.faq': '常见问题',
      'hero.title.1': '让 Windows 系统',
      'hero.title.2': '更高效、更稳定',
      'hero.sub': 'SysMaster-Pro 是一款专业的 Windows 系统性能优化工具，集系统监控、内存清理、磁盘管理、进程管理、网络监控与一键优化于一体，并提供简单版 / 专家版双界面，兼顾易用与深度。',
      'hero.cta.download': '下载最新版',
      'hero.cta.prototype': '查看交互原型',
      'hero.cta.github': 'GitHub 仓库',
      'hero.note': '免费开源 · 无需注册 · 支持普通用户与进阶用户',
      'badge.win': 'Windows 10 / 11',
      'badge.flutter': 'Flutter 3.x',
      'badge.lang': '11 种语言',
      'badge.mit': 'MIT 开源',
      'proof.free': '免费开源',
      'proof.free.lab': '无需注册 · 即开即用',
      'proof.license': 'MIT 许可证',
      'proof.license.lab': '可自由使用与再分发',
      'proof.lang': '11 种语言',
      'proof.lang.lab': '本地化界面支持',
      'proof.dual': '双界面模式',
      'proof.dual.lab': '简单版 / 专家版',
      'features.head.eyebrow': '核心功能',
      'features.head.title': '一站式系统优化能力',
      'features.head.desc': '从实时监控到一键清理，覆盖系统维护的完整场景。',
      'f.perf.title': '性能监控',
      'f.perf.desc': '实时监控 CPU、内存、磁盘与网络，查看趋势图表，设置阈值告警并生成性能分析报告。',
      'f.clean.title': '系统清理',
      'f.clean.desc': '一键释放内存，清理临时文件、缓存、日志与垃圾文件；支持自定义规则与自动清理。',
      'f.proc.title': '进程与启动项',
      'f.proc.desc': '查看并管理运行中的进程，优化开机自启程序，加快系统启动速度（结束进程需谨慎）。',
      'f.disk.title': '磁盘管理',
      'f.disk.desc': '可视化磁盘空间占用，快速定位大文件与重复文件，给出清理建议释放空间。',
      'f.net.title': '网络监控',
      'f.net.desc': '实时监控网络连接与按应用的流量分布，查看上下行速度并内置网络诊断工具。',
      'f.opt.title': '系统优化',
      'f.opt.desc': '提供系统服务、网络适配器与虚拟内存优化建议，支持一键全面优化。',
      'f.log.title': '日志管理',
      'f.log.desc': '查看、筛选、搜索与导出系统日志和操作记录，便于排查问题。',
      'f.dual.title': '双界面模式',
      'f.dual.desc': '简单版精简高频功能，专家版开放全部能力；顶栏一键切换，即时生效并持久化。',
      'f.sched.title': '定时维护',
      'f.sched.desc': '设置周期性自动扫描、清理、备份与健康检查，让系统始终保持最佳状态。',
      'highlights.head.eyebrow': '为何选择',
      'highlights.head.title': '为效率而设计的细节',
      'highlights.head.desc': '既要强大的优化能力，也要安全与好用。',
      'h.one.title': '一键优化',
      'h.one.desc': '单击按钮即可执行全面的系统优化，无需逐项操作。',
      'h.smart.title': '智能清理',
      'h.smart.desc': '自动识别可清理文件，安全释放磁盘空间，支持自动任务。',
      'h.monitor.title': '实时监控',
      'h.monitor.desc': '持续监控系统状态，及时发现并处理异常与瓶颈。',
      'h.safe.title': '删除安全',
      'h.safe.desc': '清理文件先入回收站（软删除），误删可从回收站恢复。',
      'h.dual.title': '双界面模式',
      'h.dual.desc': '简单版 / 专家版随时切换，兼顾新手易用与进阶深度。',
      'h.modern.title': '现代化界面',
      'h.modern.desc': '基于 shadcn/ui 设计系统，操作直观、信息清晰。',
      'tech.head.eyebrow': '技术栈',
      'tech.head.title': '扎实的工程底座',
      'tech.head.desc': '采用成熟的跨平台框架与持续集成，稳定可靠。',
      'docs.head.eyebrow': '资源与链接',
      'docs.head.title': '快速访问项目',
      'docs.head.desc': '源码、文档、原型与更新日志，一应俱全。',
      'd.repo.title': 'GitHub 仓库',
      'd.repo.meta': '源码、Issue 与协作',
      'd.rel.title': '下载 / Releases',
      'd.rel.meta': '获取最新稳定版安装包',
      'd.issue.title': '问题反馈',
      'd.issue.meta': '提交 Bug 与功能建议',
      'd.proto.title': '交互原型',
      'd.proto.meta': '高保真 shadcn/ui 原型',
      'd.doc.title': '项目文档',
      'd.doc.meta': '架构规范与功能总览',
      'd.changelog.title': '更新日志',
      'd.changelog.meta': '版本历史与变更说明',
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
      'faq.q2': '结束进程会有什么后果？',
      'faq.a2': '结束系统关键进程可能导致系统不稳定。请仅结束您确认安全的进程，操作前会进行二次确认。',
      'faq.q3': '如何禁用开机自启动？',
      'faq.a3': '在「启动项管理」页面找到要禁用的程序，将开关关闭即可，可显著加快启动速度。',
      'faq.q4': '误删了文件怎么办？',
      'faq.a4': '清理功能删除的文件会先移入 Windows 回收站（软删除），可从回收站恢复；也可在「C 盘清理」中主动清空回收站。',
      'cta.title': '立即让系统焕然一新',
      'cta.desc': '免费、开源、即开即用。几分钟即可上手。',
      'cta.download': '下载 SysMaster-Pro',
      'cta.github': '在 GitHub 上查看',
      'foot.tagline': '专业的 Windows 系统性能优化工具，让系统更高效、更稳定。',
      'foot.col1': '项目',
      'foot.col2': '资源',
      'foot.col3': '功能',
      'foot.github': 'GitHub 仓库',
      'foot.download': '下载',
      'foot.issue': '问题反馈',
      'foot.changelog': '更新日志',
      'foot.doc': '项目文档',
      'foot.proto': '交互原型',
      'foot.design': '设计系统',
      'foot.license': '开源协议 (MIT)',
      'foot.f1': '性能监控',
      'foot.f2': '系统清理',
      'foot.f3': '磁盘管理',
      'foot.f4': '双界面模式',
      'foot.copyright': '© 2026 SysMaster-Pro · 基于 MIT 许可证开源',
      'foot.star': 'Star on GitHub',
      'lang.toggle': 'EN'
    },
    en: {
      'nav.features': 'Features',
      'nav.highlights': 'Highlights',
      'nav.tech': 'Tech Stack',
      'nav.docs': 'Docs',
      'nav.requirements': 'Requirements',
      'nav.faq': 'FAQ',
      'hero.title.1': 'Make Windows',
      'hero.title.2': 'faster and steadier',
      'hero.sub': 'SysMaster-Pro is a professional Windows performance optimizer combining real-time monitoring, memory cleanup, disk management, process control, network monitoring and one-click optimization, with Simple / Expert dual interfaces for both ease and depth.',
      'hero.cta.download': 'Download Latest',
      'hero.cta.prototype': 'View Prototype',
      'hero.cta.github': 'GitHub Repo',
      'hero.note': 'Free & open source · No sign-up · For everyone',
      'badge.win': 'Windows 10 / 11',
      'badge.flutter': 'Flutter 3.x',
      'badge.lang': '11 Languages',
      'badge.mit': 'MIT License',
      'proof.free': 'Free & Open Source',
      'proof.free.lab': 'No sign-up · Ready to use',
      'proof.license': 'MIT Licensed',
      'proof.license.lab': 'Free to use & redistribute',
      'proof.lang': '11 Languages',
      'proof.lang.lab': 'Localized interface',
      'proof.dual': 'Dual Interface',
      'proof.dual.lab': 'Simple / Expert mode',
      'features.head.eyebrow': 'Core Features',
      'features.head.title': 'All-in-one optimization',
      'features.head.desc': 'From real-time monitoring to one-click cleanup — the full system care scenario.',
      'f.perf.title': 'Performance Monitor',
      'f.perf.desc': 'Track CPU, memory, disk and network in real time, view trend charts, set threshold alerts and generate performance reports.',
      'f.clean.title': 'System Cleaner',
      'f.clean.desc': 'Free memory in one click, clean temp files, caches, logs and junk; supports custom rules and auto cleanup.',
      'f.proc.title': 'Process & Startup',
      'f.proc.desc': 'Manage running processes and optimize startup items to speed up boot (end processes with care).',
      'f.disk.title': 'Disk Manager',
      'f.disk.desc': 'Visualize disk usage, locate large and duplicate files, and get cleanup suggestions to free space.',
      'f.net.title': 'Network Monitor',
      'f.net.desc': 'Monitor connections and per-app traffic, view up/down speed with built-in network diagnostics.',
      'f.opt.title': 'System Optimizer',
      'f.opt.desc': 'Get advice on services, adapters and virtual memory; run full optimization in one click.',
      'f.log.title': 'Log Manager',
      'f.log.desc': 'View, filter, search and export system logs and operation history for easy troubleshooting.',
      'f.dual.title': 'Dual Interface',
      'f.dual.desc': 'Simple mode trims frequent tasks; Expert mode unlocks everything — toggle from the top bar, instant and persistent.',
      'f.sched.title': 'Scheduled Care',
      'f.sched.desc': 'Run periodic auto scan, cleanup, backup and health check to keep your system in top shape.',
      'highlights.head.eyebrow': 'Why Choose',
      'highlights.head.title': 'Details built for efficiency',
      'highlights.head.desc': 'Powerful optimization, yet safe and easy to use.',
      'h.one.title': 'One-click Optimize',
      'h.one.desc': 'Run a full system optimization with a single click — no step-by-step hassle.',
      'h.smart.title': 'Smart Cleanup',
      'h.smart.desc': 'Auto-detect cleanable files, safely free disk space, support automation.',
      'h.monitor.title': 'Real-time Monitor',
      'h.monitor.desc': 'Continuously watch system status, catch anomalies and bottlenecks early.',
      'h.safe.title': 'Safe Deletion',
      'h.safe.desc': 'Cleaned files go to Recycle Bin (soft delete) first — recoverable if mistaken.',
      'h.dual.title': 'Dual Interface',
      'h.dual.desc': 'Switch Simple / Expert anytime — friendly for beginners, deep for pros.',
      'h.modern.title': 'Modern UI',
      'h.modern.desc': 'Built on the shadcn/ui design system — intuitive and clear.',
      'tech.head.eyebrow': 'Tech Stack',
      'tech.head.title': 'Solid engineering base',
      'tech.head.desc': 'Mature cross-platform framework with CI — stable and reliable.',
      'docs.head.eyebrow': 'Resources',
      'docs.head.title': 'Quick access',
      'docs.head.desc': 'Source, docs, prototype and changelog — all in one place.',
      'd.repo.title': 'GitHub Repo',
      'd.repo.meta': 'Source, Issues & collaboration',
      'd.rel.title': 'Download / Releases',
      'd.rel.meta': 'Get the latest stable installer',
      'd.issue.title': 'Feedback',
      'd.issue.meta': 'Report bugs & suggest features',
      'd.proto.title': 'Interactive Prototype',
      'd.proto.meta': 'High-fidelity shadcn/ui prototype',
      'd.doc.title': 'Project Docs',
      'd.doc.meta': 'Architecture & feature overview',
      'd.changelog.title': 'Changelog',
      'd.changelog.meta': 'Version history & notes',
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
      'faq.q2': 'What happens if I end a process?',
      'faq.a2': 'Ending a critical system process may destabilize the OS. Only end processes you are sure about; a confirmation is shown first.',
      'faq.q3': 'How to disable startup items?',
      'faq.a3': 'In the Startup Manager page, turn off the switch for the program you want — this noticeably speeds up boot.',
      'faq.q4': 'Deleted a file by mistake?',
      'faq.a4': 'Cleaned files go to the Windows Recycle Bin (soft delete) first and can be restored; you can also empty the bin in C Drive Cleaner.',
      'cta.title': 'Refresh your system now',
      'cta.desc': 'Free, open source, ready to use. Up and running in minutes.',
      'cta.download': 'Download SysMaster-Pro',
      'cta.github': 'View on GitHub',
      'foot.tagline': 'A professional Windows performance optimizer — faster and steadier systems.',
      'foot.col1': 'Project',
      'foot.col2': 'Resources',
      'foot.col3': 'Features',
      'foot.github': 'GitHub Repo',
      'foot.download': 'Download',
      'foot.issue': 'Feedback',
      'foot.changelog': 'Changelog',
      'foot.doc': 'Project Docs',
      'foot.proto': 'Prototype',
      'foot.design': 'Design System',
      'foot.license': 'License (MIT)',
      'foot.f1': 'Performance Monitor',
      'foot.f2': 'System Cleaner',
      'foot.f3': 'Disk Manager',
      'foot.f4': 'Dual Interface',
      'foot.copyright': '© 2026 SysMaster-Pro · MIT Licensed',
      'foot.star': 'Star on GitHub',
      'lang.toggle': '中'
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
    root.setAttribute('lang', lang === 'en' ? 'en' : 'zh-CN');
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
    lt.addEventListener('click', function () {
      var cur = root.getAttribute('lang') === 'en' ? 'en' : 'zh-CN';
      applyLang(cur === 'en' ? 'zh' : 'en');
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
