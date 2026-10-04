import express from 'express';
import cors from 'cors';
import path from 'path';
import { fileURLToPath } from 'url';
import fs from 'fs';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = process.env.PORT || 3000;
const HOST = '0.0.0.0';

app.use(cors());
app.use(express.json());

// API: 系统概览与实时监控
app.get('/api/system/status', (req, res) => {
  const cpuUsage = Math.floor(25 + Math.random() * 35);
  const memoryUsedGB = +(14.5 + Math.random() * 3.5).toFixed(1);
  const totalMemoryGB = 32;
  const memoryPercent = Math.round((memoryUsedGB / totalMemoryGB) * 100);
  
  res.json({
    status: 'healthy',
    uptime: '14天 6小时 42分钟',
    os: 'Windows 11 Pro 23H2 (Build 22631.3880)',
    cpu: {
      model: '13th Gen Intel(R) Core(TM) i7-13700K',
      cores: 16,
      threads: 24,
      usagePercent: cpuUsage,
      tempCelsius: Math.floor(48 + (cpuUsage / 100) * 22),
      frequencyGHz: +(3.4 + (cpuUsage / 100) * 1.8).toFixed(2),
    },
    memory: {
      totalGB: totalMemoryGB,
      usedGB: memoryUsedGB,
      availableGB: +(totalMemoryGB - memoryUsedGB).toFixed(1),
      usagePercent: memoryPercent,
      speedMHz: 5600,
    },
    disk: {
      drive: 'C:',
      totalGB: 512,
      usedGB: 342.8,
      freeGB: 169.2,
      usagePercent: 67,
      readSpeedMBs: +(12.4 + Math.random() * 8).toFixed(1),
      writeSpeedMBs: +(8.2 + Math.random() * 5).toFixed(1),
    },
    network: {
      adapter: 'Intel(R) Wi-Fi 6E AX211 160MHz',
      ip: '192.168.1.108',
      downloadMBs: +(1.2 + Math.random() * 2.8).toFixed(2),
      uploadMBs: +(0.4 + Math.random() * 0.8).toFixed(2),
      pingMs: Math.floor(8 + Math.random() * 6),
    },
    healthScore: Math.max(72, 100 - Math.round(cpuUsage * 0.2 + (memoryPercent - 40) * 0.3)),
  });
});

// API: 进程列表
app.get('/api/system/processes', (req, res) => {
  const processes = [
    { pid: 4820, name: 'Google Chrome', user: 'SYSTEM/User', cpu: 12.4, memoryMB: 1420, diskMBs: 4.2, status: 'Running', risk: 'safe' },
    { pid: 8912, name: 'Visual Studio Code', user: 'SYSTEM/User', cpu: 6.8, memoryMB: 840, diskMBs: 1.1, status: 'Running', risk: 'safe' },
    { pid: 1044, name: 'SysMaster-Pro Engine', user: 'SYSTEM/Admin', cpu: 1.2, memoryMB: 128, diskMBs: 0.3, status: 'Running', risk: 'safe' },
    { pid: 6128, name: 'Node.js Server', user: 'SYSTEM/User', cpu: 3.5, memoryMB: 310, diskMBs: 0.8, status: 'Running', risk: 'safe' },
    { pid: 3290, name: 'Docker Desktop Engine', user: 'SYSTEM/User', cpu: 4.1, memoryMB: 2150, diskMBs: 6.5, status: 'Running', risk: 'safe' },
    { pid: 1450, name: 'Windows Explorer', user: 'SYSTEM/User', cpu: 0.9, memoryMB: 245, diskMBs: 0.2, status: 'Running', risk: 'safe' },
    { pid: 7820, name: 'Desktop Window Manager', user: 'DWM-1', cpu: 2.1, memoryMB: 180, diskMBs: 0.0, status: 'Running', risk: 'safe' },
    { pid: 5120, name: 'Antivirus Scanner Service', user: 'SYSTEM', cpu: 5.4, memoryMB: 480, diskMBs: 8.9, status: 'Running', risk: 'safe' },
    { pid: 9811, name: 'Update Assistant Helper', user: 'SYSTEM/User', cpu: 0.2, memoryMB: 64, diskMBs: 0.0, status: 'Idle', risk: 'warning' },
    { pid: 2718, name: 'Unverified Background Agent', user: 'SYSTEM/User', cpu: 8.7, memoryMB: 520, diskMBs: 12.4, status: 'Suspicious', risk: 'high' }
  ];
  res.json({ total: processes.length, items: processes });
});

// API: 扫描垃圾
app.post('/api/system/clean/scan', (req, res) => {
  res.json({
    scanTime: new Date().toISOString(),
    totalCleanableMB: 14850,
    categories: [
      { id: 'system_temp', name: '系统临时文件', sizeMB: 4820, count: 1240, selected: true },
      { id: 'browser_cache', name: '浏览器缓存与数据', sizeMB: 3620, count: 8520, selected: true },
      { id: 'recycle_bin', name: '回收站残留', sizeMB: 2980, count: 42, selected: true },
      { id: 'app_logs', name: '第三方应用日志', sizeMB: 1430, count: 680, selected: true },
      { id: 'windows_update', name: 'Windows 更新备份包', sizeMB: 2000, count: 18, selected: false }
    ]
  });
});

// API: 执行优化
app.post('/api/system/optimize', (req, res) => {
  const { actions = [] } = req.body;
  res.json({
    success: true,
    message: '系统优化执行成功',
    appliedCount: actions.length || 6,
    reclaimedMemoryMB: 2450,
    cleanedDiskMB: 3820,
    boostPercentage: 18.5,
    timestamp: new Date().toISOString()
  });
});

// 静态资源托管
const prototypeDir = path.join(__dirname, 'prototype');
const siteDir = path.join(__dirname, 'site');

// 优先提供 prototype 的 css / js 路径
app.use('/css', express.static(path.join(prototypeDir, 'css')));
app.use('/js', express.static(path.join(prototypeDir, 'js')));
app.use('/prototype', express.static(prototypeDir));
app.use('/site', express.static(siteDir));

// 提供 landing page / site 静态文件
app.get('/site', (req, res) => {
  res.sendFile(path.join(siteDir, 'index.html'));
});

// 提供线框图路由
app.get('/wireframes', (req, res) => {
  res.sendFile(path.join(prototypeDir, 'wireframes.html'));
});

// 根目录与 /app 默认渲染 SysMaster-Pro 主交互系统
app.get('/', (req, res) => {
  res.sendFile(path.join(prototypeDir, 'prototype.html'));
});

app.get('/app', (req, res) => {
  res.sendFile(path.join(prototypeDir, 'prototype.html'));
});

// 404 回退到主应用
app.use((req, res) => {
  if (req.accepts('html')) {
    res.sendFile(path.join(prototypeDir, 'prototype.html'));
  } else {
    res.status(404).json({ error: 'Resource not found' });
  }
});

app.listen(PORT, HOST, () => {
  console.log(`[SysMaster-Pro] Dev server running at http://${HOST}:${PORT}`);
});
