#!/usr/bin/env node
// scripts/check_github_seo.mjs — GitHub 仓库 SEO/GEO 体检（零依赖，手动/定期运行）
//
// 检查公开仓库元数据、README 结构、Release 口径、Wiki 状态、社交预览图尺寸与官网可达性。
// 不接入 CI：依赖 GitHub 公网与 Rate Limit，避免构建链路受外部网络波动影响。
// 用法：node scripts/check_github_seo.mjs
// 可选：GITHUB_TOKEN=... node scripts/check_github_seo.mjs

import { readFileSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');
const OWNER = 'sutchan';
const REPO = 'SysMaster-Pro';
const API = `https://api.github.com/repos/${OWNER}/${REPO}`;
const headers = {
  Accept: 'application/vnd.github+json',
  'User-Agent': 'SysMaster-Pro-SEO-Audit',
  ...(process.env.GITHUB_TOKEN ? { Authorization: `Bearer ${process.env.GITHUB_TOKEN}` } : {}),
};

const checks = [];
const add = (name, pass, weight, detail) => checks.push({ name, pass, weight, detail });

const readme = readFileSync(join(ROOT, 'README.md'), 'utf8');
const imagePath = join(ROOT, 'docs/images/github-social-preview.png');

async function getJson(url) {
  const res = await fetch(url, { headers, signal: AbortSignal.timeout(15000) });
  if (!res.ok) throw new Error(`${url} -> ${res.status}`);
  return res.json();
}

async function getJsonSafe(url) {
  try {
    return await getJson(url);
  } catch (err) {
    console.error(`! 跳过 ${url}：${err.message}`);
    return null;
  }
}

function pngSize(path) {
  if (!existsSync(path)) return null;
  const b = readFileSync(path);
  if (b.length < 24 || b.toString('ascii', 1, 4) !== 'PNG') return null;
  return { width: b.readUInt32BE(16), height: b.readUInt32BE(20) };
}

const repo = await getJsonSafe(API);
if (!repo) {
  console.error('无法读取 GitHub 仓库元数据（网络不可达或 API 限流）。请设置 GITHUB_TOKEN 后重试；本次不评分。');
  process.exit(2);
}
const releasesRaw = await getJsonSafe(`${API}/releases?per_page=10`);
const releases = releasesRaw || [];

const desc = repo.description || '';
const descWords = ['Windows', '系统优化', 'Rust', 'Iced', '监控', 'GPL-2.0'];
add('About 描述覆盖核心检索词', descWords.every((w) => desc.includes(w)), 20,
  `${desc.length} 字；命中 ${descWords.filter((w) => desc.includes(w)).join('、')}`);

const topic = new Set(repo.topics || []);
const mustTopics = ['rust', 'iced', 'windows', 'windows-10', 'windows-11',
  'system-optimizer', 'system-monitor', 'system-cleaner', 'disk-cleanup',
  'memory-cleaner', 'startup-manager', 'open-source'];
add('Topics 数量与关键标签', topic.size >= 18 && mustTopics.every((t) => topic.has(t)), 20,
  `${topic.size} 个；缺失 ${mustTopics.filter((t) => !topic.has(t)).join(', ') || '无'}`);

const sections = ['## 项目速览', '## 项目简介', '## 核心功能', '## 安装与使用',
  '## 使用示例', '## 常见问题（FAQ）', '## 项目架构', '## 许可证', '## 项目引用信息'];
const missingSections = sections.filter((s) => !readme.includes(s));
add('README 结构与可引用段落', missingSections.length === 0 && readme.includes('SysMaster-Pro'),
  25, missingSections.length ? `缺 ${missingSections.join(' / ')}` : `${readme.split('\n').length} 行，9 个必需章节齐全`);

const oldRelease = releases.find((r) => r.tag_name === 'v1.8.11');
const body = oldRelease?.body || '';
add('历史 Release 不再指向旧仓库/旧技术栈', Boolean(releasesRaw) && Boolean(oldRelease) &&
  !body.includes('Tanox/SysMaster-Pro') && !body.includes('compare/v1.0.16'),
  15, releasesRaw
    ? (oldRelease ? `${body.length} 字；旧链接残留 ${body.includes('Tanox/SysMaster-Pro') ? '有' : '无'}` : '未找到 v1.8.11')
    : 'Release API 不可达');

const community = ['CONTRIBUTING.md', '.github/CODE_OF_CONDUCT.md', '.github/SECURITY.md'];
const linked = community.filter((f) => readme.includes(f));
add('README 链接贡献/行为/安全文件', linked.length === community.length, 5,
  `已链接 ${linked.length}/${community.length}`);

let wikiHomeOk = false;
let wikiDetail = 'Home.md 未发布';
for (let attempt = 0; attempt < 2 && !wikiHomeOk; attempt++) {
  try {
    const wikiRes = await fetch(
      `https://raw.githubusercontent.com/wiki/${OWNER}/${REPO}/Home.md`,
      { signal: AbortSignal.timeout(20000) });
    const text = wikiRes.ok ? await wikiRes.text() : '';
    wikiHomeOk = wikiRes.ok && text.trim().length > 80;
    wikiDetail = wikiRes.ok ? `Home.md ${wikiRes.status}，${text.length} 字` : `Home.md ${wikiRes.status}`;
  } catch (err) {
    wikiDetail = `Home.md 不可达：${err.message}`;
    await new Promise((r) => setTimeout(r, 1500));
  }
}
add('Wiki 已启用且有可访问首页', Boolean(repo.has_wiki) && wikiHomeOk, 5,
  `has_wiki=${repo.has_wiki}；${wikiDetail}`);

const size = pngSize(imagePath);
add('社交预览图存在且为 1280×640', Boolean(size && size.width === 1280 && size.height === 640), 5,
  size ? `${size.width}×${size.height}` : '缺少 docs/images/github-social-preview.png');

let homepageOk = false;
if (repo.homepage) {
  try {
    const r = await fetch(repo.homepage,
      { redirect: 'follow', method: 'HEAD', signal: AbortSignal.timeout(15000) });
    homepageOk = r.ok;
  } catch { homepageOk = false; }
}
add('About 官网可达', Boolean(repo.homepage) && homepageOk, 5,
  repo.homepage ? `${repo.homepage} -> ${homepageOk ? 'OK' : '不可达'}` : '未设置');

const total = checks.reduce((s, c) => s + (c.pass ? c.weight : 0), 0);
const max = checks.reduce((s, c) => s + c.weight, 0);
console.log(`GitHub SEO/GEO 体检：${total}/${max}\n`);
for (const c of checks) console.log(`${c.pass ? '✓' : '✗'} [${c.weight}] ${c.name} — ${c.detail}`);
console.log(`\n评分：${Math.round((total / max) * 100)}/100`);
if (process.argv.includes('--strict') && total < max) process.exit(1);
