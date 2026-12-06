// scripts/version-shared.mjs
// 版本读取、槽位枚举与文档头解析：同步与校验共用，避免两套口径。
import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join } from 'node:path';
import {
  LIVING_DOC_DIRS,
  LIVING_DOC_FILES,
  ARCHIVED_DOC_FILES,
  DOC_CHANGELOG_FILE,
  TASKS_DONE_FILE,
} from './version-targets.mjs';

export const VERSION_FILE = 'VERSION';
export const SEMVER_RE = /^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/;
export const SEMVER_TOKEN_RE = /\b\d+\.\d+\.\d+\b/g;

export function validateVersion(version, label = '版本号') {
  if (!SEMVER_RE.test(version)) {
    throw new Error(`${label} 必须是 X.Y.Z（无 v 前缀、无预发布后缀）：${version}`);
  }
}

export function readVersion(root = process.cwd()) {
  const file = join(root, VERSION_FILE);
  if (!existsSync(file)) throw new Error(`缺少唯一版本源 ${VERSION_FILE}`);
  const raw = readFileSync(file, 'utf8');
  const version = raw.trim();
  validateVersion(version, `${VERSION_FILE} 内容`);
  const singleLine = raw.replace(/\r?\n$/, '');
  if (singleLine.includes('\n') || singleLine.includes('\r') || singleLine !== version) {
    throw new Error(`${VERSION_FILE} 必须是单行 X.Y.Z，不能有空行、前后空格或注释`);
  }
  return version;
}

export function read(root, file) {
  const path = join(root, file);
  if (!existsSync(path)) throw new Error(`缺少版本槽位文件：${file}`);
  return readFileSync(path, 'utf8');
}

export function countToken(content, token) {
  return content.split(token).length - 1;
}

export function escapeRe(text) {
  return text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

export function tokenSpec(template) {
  return typeof template === 'string' ? { value: template, min: 1 } : template;
}

function listMarkdown(root, dir) {
  const abs = join(root, dir);
  if (!existsSync(abs)) return [];
  const out = [];
  for (const name of readdirSync(abs)) {
    const rel = `${dir}/${name}`;
    const stat = statSync(join(root, rel));
    if (stat.isDirectory()) out.push(...listMarkdown(root, rel));
    else if (name.endsWith('.md')) out.push(rel);
  }
  return out;
}

export function livingDocs(root) {
  const files = [...LIVING_DOC_FILES];
  for (const dir of LIVING_DOC_DIRS) files.push(...listMarkdown(root, dir));
  return [...new Set(files)]
    .filter((file) => !ARCHIVED_DOC_FILES.includes(file))
    .sort();
}

export function docVersions(content, file) {
  const found = [];
  const fields = file === TASKS_DONE_FILE
    ? ['项目版本']
    : ['文档版本', '对应应用版本'];
  for (const field of fields) {
    const re = new RegExp(`\\*\\*${field}\\*\\*:\\s*v?(\\d+\\.\\d+\\.\\d+)`, 'g');
    for (const match of content.matchAll(re)) found.push({ field, value: match[1] });
  }
  if (file === DOC_CHANGELOG_FILE) {
    const m = content.match(/当前文档版本：\*\*(\d+\.\d+\.\d+)\*\*（对应应用版本 v(\d+\.\d+\.\d+)/);
    if (m) found.push({ field: '文档版本', value: m[1] }, { field: '对应应用版本', value: m[2] });
  }
  return found;
}
