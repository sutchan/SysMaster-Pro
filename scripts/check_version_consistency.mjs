// check_version_consistency.mjs — SysMaster-Pro 版本展示位一致性校验（T-14）
//
// 单一权威源：pubspec.yaml 的 version 字段。本脚本核对所有对外展示版本号，
// 发现不一致即退出 1（CI 门禁失败）。覆盖位：
//   - README.md 徽章 (Version-vX.Y.Z) 与页脚 (**版本**: vX.Y.Z)
//   - CHANGELOG.md 顶部小节 (## [X.Y.Z])
//   - lib/screens/about_screen.dart 的 _appVersion 常量
//   - prototype/js/app.js 的 APP_VERSION 常量（驱动原型徽章/页脚）
//
// 用法：node scripts/check_version_consistency.mjs
import { readFileSync, existsSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = resolve(__dirname, '..');

function read(p) {
  const f = resolve(root, p);
  return existsSync(f) ? readFileSync(f, 'utf8') : null;
}

function extract(re, text) {
  const m = text && text.match(re);
  return m ? m[1] : null;
}

const pubspec = read('pubspec.yaml');
const pubspecVer = extract(/^version:\s*([^\s#]+)/m, pubspec);
if (!pubspecVer) {
  console.error('FAIL: 无法解析 pubspec.yaml 的 version 字段');
  process.exit(1);
}

const errors = [];
function check(label, actual) {
  if (actual == null) {
    errors.push(`[缺失] ${label}：未找到版本号`);
    return;
  }
  if (actual !== pubspecVer) {
    errors.push(`[不一致] ${label}：实际 ${actual}，应为 ${pubspecVer}`);
  }
}

const readme = read('README.md');
check('README 徽章', extract(/Version-v([\d.]+)/, readme));
check('README 页脚', extract(/\*\*版本\*\*:\s*v([\d.]+)/, readme));

const changelog = read('CHANGELOG.md');
check('CHANGELOG 顶部版本', extract(/^##\s*\[([\d.]+)\]/m, changelog));

const about = read('lib/screens/about_screen.dart');
check('关于页 _appVersion', extract(/_appVersion\s*=\s*'([\d.]+)'/, about));

const appjs = read('prototype/js/app.js');
check('原型 APP_VERSION', extract(/APP_VERSION\s*=\s*'([\d.]+)'/, appjs));

if (errors.length) {
  console.error('版本一致性校验失败：');
  for (const e of errors) console.error('  - ' + e);
  process.exit(1);
}
console.log(`版本一致性校验通过：所有展示位均为 v${pubspecVer}`);
