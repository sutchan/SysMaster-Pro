/* data-visuals.js — 演示数据（可视区块）（v1.8.225 自 data.js 拆分） */
'use strict';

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
