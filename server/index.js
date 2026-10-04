// server/index.js v1.8.146
// SysMaster-Pro 本地开发服务器（Express）。
//
// 职责：装配 mock API + 托管静态页面，**非生产服务**。
//   - /api/system/*  演示用假数据（数据源见 mock/system_data.js）
//   - /             高保真原型 prototype/prototype.html
//   - /site         落地页 site/index.html
//   - /wireframes   线框图 prototype/wireframes.html
//
// 启动：node server/index.js（或 npm run dev / npm start）
import express from 'express';
import cors from 'cors';
import path from 'path';
import { fileURLToPath } from 'url';
import { registerSystemRoutes } from './routes/system.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
// 本文件位于 server/，静态资源（prototype/、site/）位于仓库根，故取父目录。
const ROOT = path.join(__dirname, '..');

const app = express();
const PORT = process.env.PORT || 3000;
const HOST = '0.0.0.0';

app.use(cors());
app.use(express.json());

registerSystemRoutes(app);

// 静态资源托管
const prototypeDir = path.join(ROOT, 'prototype');
const siteDir = path.join(ROOT, 'site');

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
