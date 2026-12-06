// scripts/version-core.mjs
// 把权威版本同步到全部消费者；校验逻辑在 version-check.mjs。
import { writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { WHOLE_TARGETS, TASKS_DONE_FILE, DOC_CHANGELOG_FILE } from './version-targets.mjs';
import {
  VERSION_FILE,
  readVersion,
  validateVersion,
  read,
  livingDocs,
  docVersions,
  escapeRe,
  tokenSpec,
} from './version-shared.mjs';

export { VERSION_FILE, readVersion, validateVersion } from './version-shared.mjs';
export { checkAll } from './version-check.mjs';

function rewriteWhole(content, target, version, oldVersion) {
  if (target.lockPackages) {
    for (const name of target.lockPackages) {
      const re = new RegExp(`(name = "${escapeRe(name)}"\\r?\\nversion = ")(\\d+\\.\\d+\\.\\d+)(")`);
      content = content.replace(re, `$1${version}$3`);
    }
    return content;
  }
  // 有登记 token 的目标只改登记位置，不依赖 oldVersion：
  // 即使有人先手改 VERSION 再运行默认同步，也能把旧字面量拉回权威值。
  if (target.tokens?.length) {
    for (const template of target.tokens) {
      const spec = tokenSpec(template);
      const [prefix, suffix] = spec.value.split('{v}');
      const re = new RegExp(`${escapeRe(prefix)}(\\d+\\.\\d+\\.\\d+)${escapeRe(suffix ?? '')}`, 'g');
      content = content.replace(re, () => `${prefix}${version}${suffix ?? ''}`);
    }
  }
  if (target.scanSemver) {
    const versionRe = new RegExp(`(?<![0-9.])${escapeRe(oldVersion)}(?![0-9.])`, 'g');
    content = content.replace(versionRe, version);
  }
  return content;
}

function rewriteDoc(content, file, version, tasksDoneFile) {
  const fieldRe = file === tasksDoneFile
    ? /(\*\*项目版本\*\*:\s*v?)(\d+\.\d+\.\d+)/g
    : /(\*\*(?:文档版本|对应应用版本)\*\*:\s*)(\d+\.\d+\.\d+)/g;
  content = content.replace(fieldRe, `$1${version}`);
  return content;
}

function rewriteChangelog(content, version, file, docChangelogFile) {
  if (file === docChangelogFile) {
    content = content.replace(
      /(当前文档版本：\*\*)(\d+\.\d+\.\d+)(\*\*（对应应用版本 v)(\d+\.\d+\.\d+)/,
      `$1${version}$3${version}`,
    );
  }
  return content;
}

export function syncAll(root = process.cwd(), next = readVersion(root)) {
  validateVersion(next);
  const oldVersion = readVersion(root);
  const changes = [];
  for (const target of WHOLE_TARGETS) {
    const before = read(root, target.file);
    const after = rewriteWhole(before, target, next, oldVersion);
    if (after !== before) changes.push({ file: target.file, after });
  }
  for (const file of livingDocs(root)) {
    const before = read(root, file);
    if (docVersions(before, file).length === 0) continue;
    let after = rewriteDoc(before, file, next, TASKS_DONE_FILE);
    after = rewriteChangelog(after, next, file, DOC_CHANGELOG_FILE);
    if (after !== before) changes.push({ file, after });
  }
  return changes;
}

export function writeChanges(root, changes, dryRun = false) {
  if (dryRun) return;
  for (const change of changes) writeFileSync(join(root, change.file), change.after);
}

export function writeVersion(root, version) {
  validateVersion(version);
  writeFileSync(join(root, VERSION_FILE), `${version}\n`);
}
