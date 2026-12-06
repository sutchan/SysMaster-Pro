// scripts/version-check.mjs
// 逐槽位校验：只报告漂移，不修改文件。
import { WHOLE_TARGETS } from './version-targets.mjs';
import {
  read,
  countToken,
  escapeRe,
  tokenSpec,
  livingDocs,
  docVersions,
  readVersion,
  SEMVER_TOKEN_RE,
} from './version-shared.mjs';

function checkWhole(root, target, version) {
  const content = read(root, target.file);
  const problems = [];
  for (const template of target.tokens ?? []) {
    const spec = tokenSpec(template);
    const token = spec.value.replaceAll('{v}', version);
    const count = countToken(content, token);
    if (count < (spec.min ?? 1)) {
      problems.push(`${target.file} 的版本槽位 ${token} 出现 ${count} 次，至少需要 ${spec.min ?? 1} 次`);
    }
  }
  if (target.lockPackages) {
    for (const name of target.lockPackages) {
      const re = new RegExp(`name = "${escapeRe(name)}"\\r?\\nversion = "(\\d+\\.\\d+\\.\\d+)"`);
      const m = content.match(re);
      if (!m) problems.push(`${target.file} 缺少 package ${name} 的 version`);
      else if (m[1] !== version) {
        problems.push(`${target.file} 的 ${name} 版本为 ${m[1]}，应为 ${version}`);
      }
    }
  } else if (target.scanSemver) {
    for (const token of content.match(SEMVER_TOKEN_RE) ?? []) {
      if (token !== version) problems.push(`${target.file} 出现旧版本字面量 ${token}`);
    }
  }
  return problems;
}

function checkDoc(root, file, version) {
  const content = read(root, file);
  const fields = docVersions(content, file);
  const problems = [];
  for (const item of fields) {
    if (item.value !== version) {
      problems.push(`${file} 的「${item.field}」为 ${item.value}，应为 ${version}`);
    }
  }
  return problems;
}

export function checkAll(root = process.cwd(), version = readVersion(root)) {
  const problems = [];
  const checked = [];
  for (const target of WHOLE_TARGETS) {
    checked.push(target.file);
    try {
      problems.push(...checkWhole(root, target, version));
    } catch (error) {
      problems.push(error.message);
    }
  }
  for (const file of livingDocs(root)) {
    const content = read(root, file);
    if (docVersions(content, file).length === 0) continue;
    checked.push(file);
    problems.push(...checkDoc(root, file, version));
  }
  if (!read(root, 'CHANGELOG.md').includes(`## [${version}]`)) {
    checked.push('CHANGELOG.md');
    problems.push(`CHANGELOG.md 缺少当前版本小节 ## [${version}]`);
  }
  return { checked, problems };
}
