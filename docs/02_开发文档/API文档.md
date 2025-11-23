# SysMaster-Pro API 文档

**版本信息**: v1.0.3
**更新日期**: 2025-11-15
**文档作者**: Sut

## 1. 引言

本API文档描述了SysMaster-Pro系统提供的应用程序编程接口(API)，旨在帮助开发者与SysMaster-Pro系统进行集成，实现自定义功能开发或自动化操作。通过这些API，您可以访问和控制SysMaster-Pro的各项功能，包括系统监控、内存优化、系统清理、启动项管理等核心模块。

### 1.1 API概述

SysMaster-Pro提供以下几种类型的API接口：

- **REST API**: 通过HTTP/HTTPS协议访问的接口，主要用于远程管理和集成
- **本地DLL API**: 直接调用本地动态链接库的接口，主要用于桌面应用程序集成
- **插件API**: 用于开发SysMaster-Pro插件的接口
- **命令行接口(CLI)**: 用于脚本和自动化操作的命令行工具

### 1.2 适用对象

本API文档适用于以下人群：

- 系统管理员希望通过API自动化执行系统维护任务
- 软件开发者希望将SysMaster-Pro功能集成到自己的应用程序中
- 插件开发者希望为SysMaster-Pro开发扩展功能

### 1.3 术语定义

| 术语 | 解释 |
|------|------|
| API | 应用程序编程接口(Application Programming Interface) |
| REST | 表述性状态转移(Representational State Transfer) |
| JSON | JavaScript对象表示法(JavaScript Object Notation) |
| DLL | 动态链接库(Dynamic Link Library) |
| CLI | 命令行接口(Command Line Interface) |
| Token | 用于API身份验证的访问令牌 |
| Response Code | API返回的状态码，指示请求处理结果 |

## 2. REST API 规范

### 2.1 基本URL

所有REST API请求的基本URL格式如下：

```
http(s)://[server_address]:[port]/api/v1/
```

其中：
- `[server_address]`: SysMaster-Pro服务器地址，本地访问通常为 `localhost` 或 `127.0.0.1`
- `[port]`: SysMaster-Pro API服务端口，默认为 `8080`
- `v1`: API版本号，当前为版本1

### 2.2 认证与授权

#### 2.2.1 获取访问令牌

在使用REST API前，需要先通过身份验证获取访问令牌：

```
POST /api/v1/auth/login
Content-Type: application/json

{
  "username": "admin",
  "password": "your_password"
}
```

**成功响应**:

```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_at": "2024-10-22T12:00:00Z",
    "user": {
      "id": 1,
      "username": "admin",
      "role": "administrator"
    }
  },
  "message": "Login successful"
}
```

#### 2.2.2 使用访问令牌

获取到访问令牌后，需要在后续的API请求中通过`Authorization`头部传递该令牌：

```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

#### 2.2.3 刷新访问令牌

访问令牌通常有一定的有效期，可以通过刷新令牌获取新的访问令牌：

```
POST /api/v1/auth/refresh
Authorization: Bearer [current_token]
```

### 2.3 请求方法

SysMaster-Pro REST API支持以下HTTP请求方法：

- **GET**: 获取资源信息
- **POST**: 创建新资源或执行特定操作
- **PUT**: 更新现有资源
- **DELETE**: 删除资源

### 2.4 响应格式

所有API响应均采用JSON格式，包含以下字段：

```json
{
  "success": true,     // 布尔值，表示请求是否成功
  "data": {},          // 包含请求结果的数据
  "message": "",      // 操作结果消息
  "error": null,       // 错误信息，请求成功时为null
  "code": 200          // HTTP状态码
}
```

### 2.5 状态码

| 状态码 | 描述 |
|--------|------|
| 200 | 请求成功 |
| 201 | 资源创建成功 |
| 204 | 请求成功，无返回内容 |
| 400 | 请求参数错误 |
| 401 | 未授权，需要身份验证 |
| 403 | 禁止访问，权限不足 |
| 404 | 资源不存在 |
| 500 | 服务器内部错误 |

## 3. 系统监控 API

### 3.1 获取系统概览

```
GET /api/v1/monitor/overview
Authorization: Bearer [token]
```

**响应示例**:

```json
{
  "success": true,
  "data": {
    "cpu": {
      "usage": 25.5,
      "cores": 8,
      "temperature": 42.0
    },
    "memory": {
      "total": 16777216,
      "used": 4294967,
      "available": 12482249,
      "usage_percent": 25.6
    },
    "disk": {
      "total": 512000000000,
      "used": 102400000000,
      "available": 409600000000,
      "usage_percent": 20.0
    },
    "network": {
      "upload_speed": 1024,
      "download_speed": 8192,
      "active_connections": 23
    },
    "uptime": 86400
  },
  "message": "System overview retrieved successfully"
}
```

### 3.2 获取CPU监控数据

```
GET /api/v1/monitor/cpu
Authorization: Bearer [token]
```

**可选查询参数**:
- `interval`: 数据采样间隔(秒)，默认为1
- `duration`: 返回数据的时间范围(秒)，默认为60

**响应示例**:

```json
{
  "success": true,
  "data": [
    {
      "timestamp": "2024-10-21T10:00:00Z",
      "usage": 25.1,
      "temperature": 42.1
    },
    {
      "timestamp": "2024-10-21T10:00:01Z",
      "usage": 25.3,
      "temperature": 42.2
    }
  ],
  "message": "CPU monitoring data retrieved successfully"
}
```

### 3.3 获取内存监控数据

```
GET /api/v1/monitor/memory
Authorization: Bearer [token]
```

**可选查询参数**:
- `interval`: 数据采样间隔(秒)，默认为1
- `duration`: 返回数据的时间范围(秒)，默认为60

**响应示例**:

```json
{
  "success": true,
  "data": [
    {
      "timestamp": "2024-10-21T10:00:00Z",
      "used": 4294967,
      "available": 12482249,
      "usage_percent": 25.6
    },
    {
      "timestamp": "2024-10-21T10:00:01Z",
      "used": 4300000,
      "available": 12477216,
      "usage_percent": 25.7
    }
  ],
  "message": "Memory monitoring data retrieved successfully"
}
```

### 3.4 获取磁盘监控数据

```
GET /api/v1/monitor/disk
Authorization: Bearer [token]
```

**可选查询参数**:
- `interval`: 数据采样间隔(秒)，默认为1
- `duration`: 返回数据的时间范围(秒)，默认为60

**响应示例**:

```json
{
  "success": true,
  "data": [
    {
      "timestamp": "2024-10-21T10:00:00Z",
      "used": 102400000000,
      "available": 409600000000,
      "usage_percent": 20.0
    },
    {
      "timestamp": "2024-10-21T10:00:01Z",
      "used": 102450000000,
      "available": 409550000000,
      "usage_percent": 20.01
    }
  ],
  "message": "Disk monitoring data retrieved successfully"
}
```

### 3.5 获取网络监控数据

```
GET /api/v1/monitor/network
Authorization: Bearer [token]
```

**可选查询参数**:
- `interval`: 数据采样间隔(秒)，默认为1
- `duration`: 返回数据的时间范围(秒)，默认为60

**响应示例**:

```json
{
  "success": true,
  "data": [
    {
      "timestamp": "2024-10-21T10:00:00Z",
      "upload_speed": 1024,
      "download_speed": 8192,
      "active_connections": 23
    },
    {
      "timestamp": "2024-10-21T10:00:01Z",
      "upload_speed": 1050,
      "download_speed": 8200,
      "active_connections": 24
    }
  ],
  "message": "Network monitoring data retrieved successfully"
}
```

## 4. 内存优化 API

### 4.1 执行快速内存清理

```
POST /api/v1/memory/clean/quick
Authorization: Bearer [token]
```

**响应示例**:

```json
{
  "success": true,
  "data": {
    "freed_memory": 536870912, // 释放的内存字节数
    "message": "Quick memory cleanup completed successfully"
  }
}
```

### 4.2 执行深度内存清理

```
POST /api/v1/memory/clean/deep
Authorization: Bearer [token]
```

**响应示例**:

```json
{
  "success": true,
  "data": {
    "freed_memory": 1073741824, // 释放的内存字节数
    "message": "Deep memory cleanup completed successfully"
  }
}
```

## 5. 系统清理 API

### 5.1 获取可清理项

```
GET /api/v1/system/cleanup/items
Authorization: Bearer [token]
```

**响应示例**:

```json
{
  "success": true,
  "data": [
    {
      "id": "temp_files",
      "name": "临时文件",
      "size": 104857600, // 字节数
      "description": "系统产生的临时文件"
    },
    {
      "id": "browser_cache",
      "name": "浏览器缓存",
      "size": 52428800,
      "description": "浏览器产生的缓存文件"
    }
  ],
  "message": "Cleanup items retrieved successfully"
}
```

### 5.2 执行系统清理

```
POST /api/v1/system/cleanup/execute
Authorization: Bearer [token]
Content-Type: application/json

{
  "items": ["temp_files", "browser_cache"]
}
```

**响应示例**:

```json
{
  "success": true,
  "data": {
    "cleaned_items": [
      {
        "id": "temp_files",
        "freed_size": 104857600
      },
      {
        "id": "browser_cache",
        "freed_size": 52428800
      }
    ],
    "total_freed_size": 157286400,
    "message": "System cleanup completed successfully"
  }
}
```

## 6. 启动项管理 API

### 6.1 获取所有启动项

```
GET /api/v1/startup/items
Authorization: Bearer [token]
```

**响应示例**:

```json
{
  "success": true,
  "data": [
    {
      "id": "chrome",
      "name": "Google Chrome",
      "path": "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe",
      "enabled": true
    },
    {
      "id": "spotify",
      "name": "Spotify",
      "path": "C:\\Users\\User\\AppData\\Roaming\\Spotify\\Spotify.exe",
      "enabled": false
    }
  ],
  "message": "Startup items retrieved successfully"
}
```

### 6.2 启用/禁用启动项

```
PUT /api/v1/startup/items/{id}/status
Authorization: Bearer [token]
Content-Type: application/json

{
  "enabled": true
}
```

**响应示例**:

```json
{
  "success": true,
  "data": {
    "id": "chrome",
    "name": "Google Chrome",
    "enabled": true
  },
  "message": "Startup item status updated successfully"
}
```

## 7. 进程管理 API

### 7.1 获取所有运行进程

```
GET /api/v1/process/list
Authorization: Bearer [token]
```

**响应示例**:

```json
{
  "success": true,
  "data": [
    {
      "pid": 1234,
      "name": "chrome.exe",
      "cpu_usage": 15.2,
      "memory_usage": 123456789,
      "user": "User"
    },
    {
      "pid": 5678,
      "name": "notepad.exe",
      "cpu_usage": 0.1,
      "memory_usage": 1234567,
      "user": "User"
    }
  ],
  "message": "Process list retrieved successfully"
}
```

### 7.2 结束进程

```
DELETE /api/v1/process/{pid}
Authorization: Bearer [token]
```

**响应示例**:

```json
{
  "success": true,
  "data": {
    "pid": 1234,
    "name": "chrome.exe",
    "status": "terminated"
  },
  "message": "Process terminated successfully"
}
```

## 8. 系统信息 API

### 8.1 获取操作系统信息

```
GET /api/v1/system/info/os
Authorization: Bearer [token]
```

**响应示例**:

```json
{
  "success": true,
  "data": {
    "name": "Windows 10 Pro",
    "version": "10.0.19045",
    "architecture": "64-bit",
    "build_number": "19045",
    "install_date": "2023-01-15T10:00:00Z"
  },
  "message": "OS information retrieved successfully"
}
```

### 8.2 获取硬件信息

```
GET /api/v1/system/info/hardware
Authorization: Bearer [token]
```

**响应示例**:

```json
{
  "success": true,
  "data": {
    "cpu": {
      "model": "Intel(R) Core(TM) i7-10700K CPU @ 3.80GHz",
      "cores": 8,
      "threads": 16
    },
    "memory": {
      "total_gb": 32,
      "type": "DDR4",
      "speed_mhz": 3200
    },
    "disks": [
      {
        "model": "NVMe Samsung SSD 970 EVO Plus 1TB",
        "size_gb": 1000,
        "type": "SSD"
      },
      {
        "model": "WDC WD10EZEX-08WN4A0",
        "size_gb": 1000,
        "type": "HDD"
      }
    ],
    "gpus": [
      {
        "model": "NVIDIA GeForce RTX 3070",
        "memory_gb": 8
      }
    ]
  },
  "message": "Hardware information retrieved successfully"
}
```

## 9. 日志管理 API

### 9.1 获取系统日志

```
GET /api/v1/logs
Authorization: Bearer [token]
```

**可选查询参数**:
- `level`: 日志级别 (DEBUG, INFO, WARNING, ERROR, CRITICAL)
- `start_date`: 开始日期 (YYYY-MM-DD)
- `end_date`: 结束日期 (YYYY-MM-DD)
- `limit`: 返回日志条数，默认为100

**响应示例**:

```json
{
  "success": true,
  "data": [
    {
      "timestamp": "2024-10-21T10:00:00Z",
      "level": "INFO",
      "message": "Application started successfully"
    },
    {
      "timestamp": "2024-10-21T10:05:00Z",
      "level": "ERROR",
      "message": "Failed to connect to database"
    }
  ],
  "message": "System logs retrieved successfully"
}
```

## 10. 错误处理

当API请求发生错误时，响应的`success`字段为`false`，`error`字段将包含详细的错误信息，`code`字段为相应的HTTP状态码。

**错误响应示例**:

```json
{
  "success": false,
  "data": null,
  "message": "Authentication failed",
  "error": {
    "code": "AUTH_ERROR",
    "description": "Invalid username or password"
  },
  "code": 401
}
```

## 11. 附录

### 11.1 常见问题

- **Q: 如何处理API请求频率限制？**
  - A: API请求频率限制通常通过HTTP头部 `X-RateLimit-Limit`, `X-RateLimit-Remaining`, `X-RateLimit-Reset` 返回。当达到限制时，API会返回429 Too Many Requests状态码。建议在客户端实现指数退避重试机制。

- **Q: 如何确保API通信安全？**
  - A: 始终使用HTTPS进行API通信。确保您的API密钥和访问令牌安全存储，不要在客户端代码中硬编码。定期轮换API密钥。

### 11.2 更多资源

- [SysMaster-Pro 官方网站](https://github.com/sutchan/SysMaster-Pro)
- [GitHub 仓库](https://github.com/sutchan/SysMaster-Pro)
- [问题反馈](https://github.com/sutchan/SysMaster-Pro/issues)
