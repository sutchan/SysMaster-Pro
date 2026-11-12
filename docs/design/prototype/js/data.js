/* ============================================================
   SysMaster-Pro 原型 — 演示数据 (Mock Data)
   path: docs/design/prototype/js/data.js  v1.8.191
   集中管理所有演示/占位数据，便于统一修改与接入真实 API
   ============================================================ */
'use strict';

// 仪表盘 Top 进程
const MOCK_TOP_PROCESSES = [
  { name: 'chrome.exe', icon: 'globe', cpu: 18.4, mem: '1.82 GB', disk: '12 MB/s', net: '480 KB/s', pid: 21840 },
  { name: 'Code.exe', icon: 'code-2', cpu: 12.1, mem: '980 MB', disk: '8 MB/s', net: '60 KB/s', pid: 18223 },
  { name: 'System', icon: 'cpu', cpu: 8.2, mem: '240 MB', disk: '3 MB/s', net: '0 KB/s', pid: 4 },
  { name: 'Spotify.exe', icon: 'music', cpu: 5.1, mem: '410 MB', disk: '1 MB/s', net: '320 KB/s', pid: 20123 },
  { name: 'Explorer.exe', icon: 'folder', cpu: 2.4, mem: '180 MB', disk: '2 MB/s', net: '20 KB/s', pid: 7821 },
];

// 进程管理表
const MOCK_PROCESSES = [
  { name: 'chrome.exe', icon: 'globe', user: 'Liam', cpu: 18.4, mem: 1820, disk: 12, net: 480, pri: 'Normal', pid: 21840 },
  { name: 'Code.exe', icon: 'code-2', user: 'Liam', cpu: 12.1, mem: 980, disk: 8, net: 60, pri: 'Normal', pid: 18223 },
  { name: 'System', icon: 'cpu', user: 'SYSTEM', cpu: 8.2, mem: 240, disk: 3, net: 0, pri: 'High', pid: 4 },
  { name: 'Spotify.exe', icon: 'music', user: 'Liam', cpu: 5.1, mem: 410, disk: 1, net: 320, pri: 'Normal', pid: 20123 },
  { name: 'Explorer.exe', icon: 'folder', user: 'Liam', cpu: 2.4, mem: 180, disk: 2, net: 20, pri: 'Normal', pid: 7821 },
  { name: 'MsMpEng.exe', icon: 'shield-check', user: 'SYSTEM', cpu: 1.9, mem: 310, disk: 14, net: 0, pri: 'High', pid: 2412 },
  { name: 'Discord.exe', icon: 'message-circle', user: 'Liam', cpu: 1.5, mem: 520, disk: 2, net: 120, pri: 'Normal', pid: 15622 },
  { name: 'svchost.exe', icon: 'server', user: 'SYSTEM', cpu: 1.3, mem: 160, disk: 4, net: 10, pri: 'Normal', pid: 1230 },
  { name: 'Notion.exe', icon: 'file-text', user: 'Liam', cpu: 1.1, mem: 420, disk: 3, net: 80, pri: 'BelowNormal', pid: 17310 },
  { name: 'Telegram.exe', icon: 'send', user: 'Liam', cpu: 0.6, mem: 280, disk: 1, net: 40, pri: 'Normal', pid: 16432 },
];

// 启动项表：[名称, 发布者, 耗时, 影响, 已启用, 可禁用, icon]
const MOCK_STARTUPS = [
  ['Microsoft Edge', 'Microsoft Corporation', '1.8s', '中', true, true, 'chrome'],
  ['OneDrive', 'Microsoft Corporation', '1.2s', '低', true, false, 'cloud'],
  ['Spotify', 'Spotify AB', '2.1s', '高', false, true, 'music'],
  ['Discord', 'Discord Inc.', '1.6s', '中', false, true, 'message-circle'],
  ['NVIDIA Container', 'NVIDIA', '0.9s', '低', true, false, 'cpu'],
  ['Windows Security', 'Microsoft Corporation', '2.4s', '低', true, false, 'shield-check'],
  ['Adobe Acrobat', 'Adobe Inc.', '3.1s', '高', false, true, 'file-text'],
  ['Steam', 'Valve', '2.8s', '高', false, true, 'gamepad-2'],
];

// 网络连接表：[进程, 协议, 本地, 远程, 发送, 接收]
const MOCK_NET_CONNECTIONS = [
  ['chrome.exe', 'TCP', '192.168.1.24:51233', '142.250.74.14:443', 480, 120],
  ['Code.exe', 'TCP', '192.168.1.24:50102', '13.107.42.18:443', 60, 80],
  ['Spotify.exe', 'TCP', '192.168.1.24:49023', '35.186.224.25:443', 320, 1200],
  ['MsMpEng.exe', 'TCP', '127.0.0.1:1043', '127.0.0.1:1044', 0, 0],
  ['svchost.exe', 'UDP', '0.0.0.0:5353', '224.0.0.251:5353', 10, 8],
  ['Discord.exe', 'TCP', '192.168.1.24:52218', '162.159.135.234:443', 120, 420],
  ['Telegram.exe', 'TCP', '192.168.1.24:53201', '149.154.167.51:443', 40, 210],
];

// 计划任务：[名称, 周期, 状态, 连续成功次数, 颜色, icon]
const MOCK_SCHEDULES = [
  ['每日深度清理', '每天 02:00', '已启用', 12, 'success', 'trash-2'],
  ['每周健康扫描', '周一 01:30', '已启用', 4, 'info', 'shield-check'],
  ['每月备份配置', '每月 1 日', '已启用', 1, 'primary', 'cloud-upload'],
  ['Windows 更新', '自动维护', '已启用', 8, 'warning', 'download'],
  ['系统还原点', '每周二', '已启用', 2, 'success', 'rotate-ccw'],
  ['日志归档', '每 7 天', '已禁用', 0, 'muted', 'file-archive'],
];

// 维护任务：[名称, 描述, 备注, icon, 颜色]
const MOCK_MAINTENANCE = [
  ['磁盘检查 (chkdsk)', '检查驱动器错误并尝试修复', '上次: 5 天前', 'check-circle-2', 'success'],
  ['系统文件检查 (sfc)', '扫描并修复损坏的系统文件', '上次: 12 天前', 'file-check', 'info'],
  ['DISM 映像修复', '清理组件库，修复映像状态', '上次: 22 天前', 'wrench', 'warning'],
  ['磁盘碎片整理', '合并碎片，优化读取性能', '上次: 3 天前 · 3%', 'hard-drive', 'primary'],
  ['清理 WinSxS', '清理旧版本组件，释放 C: 盘空间', '可回收 2.4 GB', 'archive', 'warning'],
  ['检查驱动器状态 (SMART)', '获取物理磁盘健康报告', '已启用 · 每周', 'activity', 'success'],
];

// 日志：[级别, 时间, 消息, 标签]
const MOCK_LOGS = [
  ['info', '10:24:18', 'SysMaster-Pro 启动完成', 'Core'],
  ['info', '10:24:21', '已成功加载监控模块 (v1.8.191)', 'Monitoring'],
  ['warning', '10:26:02', '检测到 C: 盘可用空间低于 10%', 'Disk'],
  ['info', '10:26:40', '已扫描 241,302 个文件，耗时 38.1 秒', 'Scanner'],
  ['warning', '10:27:12', '内存工作集持续增长，建议清理', 'Memory'],
  ['error', '10:28:05', '无法访问注册表项 HKLM\\…\\RunOnce (拒绝访问)', 'Startup'],
  ['info', '10:30:00', '定时任务 "每日深度清理" 已加入队列', 'Scheduler'],
  ['info', '10:30:02', '用户启动内存清理（轻度）', 'Cleanup'],
  ['success', '10:30:09', '内存清理完成，释放 482 MB', 'Cleanup'],
  ['info', '10:31:42', '已导出日志 (JSON)，大小 1.2 MB', 'LogManager'],
  ['warning', '10:32:18', '检测到可疑启动项: "RogueStarter.exe" (未签名)', 'Security'],
  ['info', '10:33:00', '网络诊断完成，延迟 12 ms', 'Network'],
];

// 设置分组：[[分组名, [[开关名, 描述, 默认开启], ...]], ...]
const MOCK_SETTINGS = [
  ['界面与体验 (Interface)', [
    ['专家版界面', '显示全部功能与高级选项（关闭则为精简的简单版）', false],
    ['动态效果', '启用悬停动画与过渡效果', true],
    ['紧凑模式', '减少组件间间距，适配小屏设备', false],
  ]],
  ['外观 (Appearance)', [
    ['深色模式', '根据使用场景切换浅色与深色界面', false],
  ]],
  ['扫描与清理 (Scanner & Cleanup)', [
    ['每日自动扫描', '每天 02:00 自动执行快速系统扫描', true],
    ['空闲时深度清理', '系统空闲 15 分钟后启动深度清理', false],
    ['清理前确认', '执行清理前显示确认对话框，避免误操作', true],
    ['保留还原点', '清理操作后创建系统还原点', true],
  ]],
  ['更新与反馈 (Updates)', [
    ['自动更新', '后台自动下载并安装产品更新', true],
    ['参与预览计划', '接收 Beta / Preview 通道的更新', false],
    ['发送匿名使用数据', '帮助我们改进产品', false],
  ]],
  ['隐私与安全 (Privacy)', [
    ['模糊敏感路径', '日志中自动哈希处理用户名及个人路径', true],
    ['阻止可疑启动项', '对未签名启动项进行二次确认', true],
    ['记录操作审计', '记录管理操作，便于回溯', true],
  ]],
];

// 内存占用细分条
const MOCK_MEMORY_BARS = [
  { label: '进程使用', value: '14.2 GB', pct: 44, color: 'var(--primary)' },
  { label: '系统缓存', value: '4.21 GB', pct: 13, color: 'var(--info)' },
  { label: '已修改', value: '2.18 GB', pct: 7, color: 'var(--warning)' },
  { label: '待机列表', value: '3.84 GB', pct: 12, color: 'var(--success)' },
  { label: '硬件保留', value: '0.58 GB', pct: 2, color: 'var(--muted-foreground)' },
  { label: '可用', value: '7.04 GB', pct: 22, color: 'transparent' },
];

// 大文件夹：[路径, 大小 GB, 占比]
const MOCK_BIG_FOLDERS = [
  ['Users/Liam/Downloads', 12.8, 45],
  ['Windows/WinSxS', 11.2, 38],
  ['ProgramData/Cache', 7.4, 24],
  ['Users/Liam/AppData/Local', 6.9, 22],
  ['Windows/Logs', 3.1, 10],
  ['Users/Liam/OneDrive', 2.8, 9],
  ['Users/Liam/Music', 2.4, 8],
  ['$Recycle.Bin', 1.9, 6],
];

// 清理项：[[名称, 描述, 大小 GB, 默认选中]]
const MOCK_CLEANUP_ITEMS = [
  ['临时文件', 'Windows 临时文件夹与用户 Temp', 4.8, true],
  ['浏览器缓存', 'Chrome / Edge / Firefox 缓存文件', 2.1, true],
  ['回收站', '所有用户的回收站内容', 3.5, true],
  ['系统更新缓存', '已安装更新的安装包', 1.1, false],
  ['旧日志文件', '系统与应用产生的日志文件 (.log / .evtx)', 0.9, true],
  ['缩略图缓存', '资源管理器图标与预览缓存', 0.3, true],
  ['错误报告', 'Windows 错误报告归档', 0.1, false],
  ['已卸载应用残留', 'ProgramData / 注册表残留项', 0.6, false],
];

// 优化卡片
const MOCK_OPTIMIZE_CARDS = [
  { t: '启动优化', desc: '禁用不需要的启动项与服务，加快开机速度。', icon: 'rocket', badge: '-8.4s', color: 'primary' },
  { t: '视觉效果', desc: '关闭不必要的动画效果，释放 CPU/GPU 资源。', icon: 'sparkles', badge: '推荐', color: 'info' },
  { t: '电源计划', desc: '切换为「高性能」或「平衡」以匹配使用场景。', icon: 'zap', badge: '当前: 平衡', color: 'warning' },
  { t: '虚拟内存', desc: '自动调整分页文件大小，避免碎片化与频繁换页。', icon: 'database', badge: '建议', color: 'primary' },
  { t: '服务精简', desc: '停止未使用的 Windows 服务，降低后台 CPU 占用。', icon: 'server-cog', badge: '8 项建议', color: 'success' },
  { t: '注册表优化', desc: '清理无效引用、残留键值，压缩注册表体积。', icon: 'file-key', badge: '专家模式', color: 'destructive' },
];

// CPU 热力值
const MOCK_CPU_HEATMAP = [32, 45, 18, 72, 28, 50, 15, 60, 22, 35, 40, 8, 55, 25, 30, 42, 15, 20, 48, 38];

// 命令面板条目：expertOnly=true 的条目在简单版（非专家模式）下不显示
// 与导航栏 data-mode 及 Rust/Tauri 重写后的简单版/专家版 10 路由保持一致
// 命令面板条目：expertOnly=true 的条目在简单版（非专家模式）下不显示
// 覆盖全部可导航屏（10 落地屏 + 规划中/开发态屏），确保无一屏不可达
const MOCK_CMDK_ITEMS = [
  { label: '系统概览', screen: 'dashboard', icon: 'layout-dashboard', expertOnly: false, keywords: 'home 首页 概览' },
  { label: 'C盘清理', screen: 'system-clean', icon: 'trash-2', expertOnly: false, keywords: '缓存 cache 垃圾 temp 临时 瘦身' },
  { label: '内存清理', screen: 'memory', icon: 'memory-stick', expertOnly: false, keywords: 'memory ram 内存 释放' },
  { label: '磁盘分析', screen: 'disk', icon: 'hard-drive', expertOnly: false, keywords: 'disk 磁盘 占用 分析' },
  { label: '启动项管理', screen: 'startup', icon: 'rocket', expertOnly: false, keywords: '开机自启 boot startup 启动' },
  { label: '系统深度优化', screen: 'optimize', icon: 'zap', expertOnly: false, keywords: 'boost 优化 speed 提速' },
  { label: '系统设置', screen: 'settings', icon: 'settings', expertOnly: false, keywords: '偏好 选项 options 配置' },
  { label: '关于与架构', screen: 'system-info', icon: 'cpu', expertOnly: false, keywords: 'sysinfo hardware 硬件 设备 about 关于' },
  { label: '进程管理', screen: 'process', icon: 'binary', expertOnly: true, keywords: '任务 进程 task manager 结束' },
  { label: '网络监控', screen: 'network', icon: 'network', expertOnly: true, keywords: 'net 网络 bandwidth wifi 带宽' },
  { label: '性能监控', screen: 'monitoring', icon: 'activity', expertOnly: true, keywords: 'performance 性能 趋势 监控' },
  { label: '审计日志', screen: 'logs', icon: 'scroll-text', expertOnly: true, keywords: 'log 日志 记录 audit 审计' },
  { label: '定时维护任务', screen: 'scheduled-tasks', icon: 'calendar-clock', expertOnly: true, keywords: '定时 schedule 任务 scheduler 维护' },
  { label: '维护任务', screen: 'maintenance', icon: 'wrench', expertOnly: true, keywords: '维护 maintenance 检查 健康' },
  { label: '组件库', screen: 'components', icon: 'box', expertOnly: true, keywords: '组件 component 设计系统 库' },
];

// 通知中心数据（D4：铃铛展开通知列表，支持已读）
const MOCK_NOTIFICATIONS = [
  { id: 'n1', level: 'warning', title: '系统优化建议', msg: '清理 2.3 GB 临时文件可提升启动速度。', time: '3 分钟前', screen: 'system-clean', read: false },
  { id: 'n2', level: 'info', title: '安全扫描已完成', msg: '共扫描 241,302 个文件，未发现威胁。', time: '1 小时前', screen: 'logs', read: false },
  { id: 'n3', level: 'success', title: '每日深度清理已执行', msg: '释放 1.42 GB 空间，系统健康度上升至 87。', time: '今天 02:00', screen: 'maintenance', read: false },
];

// 组件库：色彩令牌（仅展示 token 名 + 实时色块，零硬编 hex，C3）
const MOCK_PALETTE = [
  ['Primary', 'primary'], ['Accent', 'accent'],
  ['Success', 'success'], ['Warning', 'warning'],
  ['Destructive', 'destructive'], ['Info', 'info'],
  ['Foreground', 'foreground'], ['Muted', 'muted'],
  ['Card', 'card'], ['Border', 'border'],
  ['Ring', 'ring'], ['Background', 'background'],
];
