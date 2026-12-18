// scripts/version-targets.mjs
// 版本槽位清单：VERSION 是唯一权威源，下列文件只是「消费者」。
//
// 关联规则：
//   - whole  ：文件内所有 `X.Y.Z` 版本字面量都必须等于 VERSION；同步时强制重写。
//   - lock   ：只改指定 package 的 version 字段（Cargo.lock 还有大量依赖版本，不能全量替换）。
//   - docs   ：只改文档头部的「文档版本 / 对应应用版本 / 项目版本」字段，正文历史不碰。
// 新增任何对外展示版本的文件时必须登记，否则 check 不会发现该处漂移。

export const WHOLE_TARGETS = [
  {
    id: 'cargo-workspace',
    file: 'Cargo.toml',
    description: 'Cargo 工作区版本与头注释',
    tokens: ['version = "{v}"', 'workspace v{v}'],
    scanSemver: true,
  },
  {
    id: 'cargo-host',
    file: 'src-tauri/Cargo.toml',
    description: 'Tauri 宿主独立工作区版本',
    tokens: ['version = "{v}"'],
    scanSemver: true,
  },
  {
    id: 'cargo-lock-root',
    file: 'Cargo.lock',
    description: '根工作区锁文件项目包版本',
    lockPackages: ['sm-app', 'sm-core', 'sm-elevate', 'sm-sys', 'sm-ui'],
  },
  {
    id: 'cargo-lock-host',
    file: 'src-tauri/Cargo.lock',
    description: '宿主工作区锁文件项目包版本',
    lockPackages: ['sm-app', 'sm-core', 'sm-sys', 'sysmaster-tauri'],
  },
  {
    id: 'readme-badge',
    file: 'README.md',
    description: 'README 版本徽章（src 与 alt）',
    tokens: ['Version-v{v}--dev', 'Version: v{v}-dev'],
  },
  {
    id: 'tauri-config',
    file: 'src-tauri/tauri.conf.json',
    description: 'Tauri 版本字段与窗口标题',
    tokens: ['"version": "{v}"', '"title": "SysMaster-Pro v{v}"'],
  },
  {
    id: 'site-index',
    file: 'site/index.html',
    description: '官网 JSON-LD、徽章、meta 与三语文案',
    tokens: ['"softwareVersion": "{v}"', { value: 'v{v}', min: 4 }],
  },
  {
    id: 'site-app',
    file: 'site/app.js',
    description: '官网 APP_VERSION 与三语 devnote/FAQ',
    tokens: ["APP_VERSION = '{v}'", { value: 'v{v}-dev', min: 6 }],
  },
  {
    id: 'prototype-html',
    file: 'docs/design/prototype/prototype.html',
    description: '高保真原型标题、徽章、页脚（4 处）',
    tokens: [{ value: 'v{v}', min: 4 }],
  },
  {
    id: 'prototype-wireframes',
    file: 'docs/design/prototype/wireframes.html',
    description: '线框原型版本徽章',
    tokens: ['v{v}'],
  },
  {
    id: 'prototype-app-shell',
    file: 'docs/design/prototype/js/app-shell.js',
    description: '原型 APP_VERSION',
    tokens: ["APP_VERSION = '{v}'"],
  },
  ...['app-navigation', 'app-runtime', 'data-visuals', 'interactions-actions',
    'interactions-cmdk', 'interactions-panels', 'interactions-selection', 'tables-lists']
    .map((name) => ({
      id: `prototype-${name}`,
      file: `docs/design/prototype/js/${name}.js`,
      description: `${name}.js 头注释`,
      tokens: ['v{v}'],
    })),
];

// 只看「现行文档」的头部字段；轮次归档 / 代码评审快照 / 迁移历史一律冻结。
// 现行集 = 规范、当前用户文档、CI 构建文档、架构总览、设计规范；
// development / features / installation / operations / technical / testing /
// user-guide 属 Flutter 时代历史档案，其头部版本是历史事实，不参与自动同步。
export const LIVING_DOC_DIRS = [
  'docs/architecture',
  'docs/build',
  'docs/current',
  'docs/design',
  'docs/standards',
];

export const LIVING_DOC_FILES = [
  'CONTRIBUTING.md',
  'docs/STATE.md',
  'docs/INDEX.md',
  'docs/ROADMAP.md',
  'docs/security-regression.md',
  'docs/docs-changelog.md',
  'docs/tasks.md',
  'docs/tasks-done.md',
];

// 目录内被明确标注为「历史归档」的单篇文档，不随版本刷新。
export const ARCHIVED_DOC_FILES = [
  'docs/architecture/architecture.md',
  'docs/development/架构设计.md',
];

// 特殊头部：不是「文档版本」字段，但有当前版本槽位。
export const DOC_CHANGELOG_FILE = 'docs/docs-changelog.md';
export const TASKS_DONE_FILE = 'docs/tasks-done.md';
