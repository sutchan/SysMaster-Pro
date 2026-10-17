// src/router.ts v1.8.168
// 应用路由器：仅组装 routes（M-03；M-15 引入保活路由方案）。
import { createBrowserRouter } from 'react-router-dom';
import { routes } from './routes';

export const router = createBrowserRouter(routes);
