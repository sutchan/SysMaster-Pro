// server/routes/system.js v1.8.146
// 系统监控相关路由：仅做 HTTP 装配，数据来源见 ../mock/system_data.js。
import {
  buildCleanScan,
  buildOptimizeResult,
  buildProcessList,
  buildSystemStatus,
} from '../mock/system_data.js';

/**
 * 注册 /api/system/* 路由。
 * @param {import('express').Express} app Express 应用实例
 */
export function registerSystemRoutes(app) {
  // 系统概览与实时监控
  app.get('/api/system/status', (req, res) => {
    res.json(buildSystemStatus());
  });

  // 进程列表
  app.get('/api/system/processes', (req, res) => {
    const processes = buildProcessList();
    res.json({ total: processes.length, items: processes });
  });

  // 扫描垃圾
  app.post('/api/system/clean/scan', (req, res) => {
    res.json(buildCleanScan());
  });

  // 执行优化
  app.post('/api/system/optimize', (req, res) => {
    const { actions = [] } = req.body;
    res.json(buildOptimizeResult(actions.length));
  });
}
