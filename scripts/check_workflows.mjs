// check_workflows.mjs — GitHub Actions 工作流结构校验（轻量，零依赖）
//
// ## 为什么需要它
//
// 仓库此前没有任何针对 `.github/workflows/*.yml` 的校验。一次 YAML 缩进错误
// 只会让 Action 在**运行时**失败（标红但报错晦涩），而 CI 配置文件从不被
// `flutter analyze` / `cargo clippy` 覆盖。版本门禁与大文件门禁都盯源码，
// 却没人盯「门禁本身能否被正确解析」——而 Rust 重构期正是一次大规模改写
// 工作流的时机，风险窗口最大。
//
// ## 为什么不用 YAML 解析库
//
// CI 的 Node 环境是干净的（`scripts/` 全为零依赖 .mjs）。为「查缩进与必填键」
// 引入 js-yaml 等于为 linting 增加供应链面，与项目依赖最小化取向相悖。
//
// ## 关键实现细节：块标量必须被排除
//
// YAML 的字面量块（`run: |` / `description: >` 等）内部，缩进是**内容**而非结构。
// shell 脚本的续行（如 `cmd \` 换行后接 `| grep ...`）可以有任意缩进，
// 例如 pages.yml 的 13 空格续行完全合法。因此所有缩进与键抽取检查都必须
// 先剔除块标量内容，否则会把合法 shell 续行误报成结构错误。
//
// 本校验器**不是**完整 YAML 解析器，只覆盖以下结构不变量；
// 无法发现锚点、多行标量等高级语法的语义问题。
import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const dir = resolve(root, '.github/workflows');

if (!existsSync(dir)) {
  console.error('FAIL: 未找到 .github/workflows 目录');
  process.exit(1);
}

const errors = [];

/** 去掉行尾注释，但不动引号内的 `#`。 */
function stripComment(line) {
  let inS = false;
  let inD = false;
  for (let i = 0; i < line.length; i++) {
    const c = line[i];
    if (c === "'" && !inD) inS = !inS;
    else if (c === '"' && !inS) inD = !inD;
    else if (c === '#' && !inS && !inD) {
      if (i === 0 || /\s/.test(line[i - 1])) return line.slice(0, i);
    }
  }
  return line;
}

/**
 * 把文件解析成「结构行」序列，块标量内容被整体剔除。
 * @returns {{indent:number,text:string,lineNo:number}[]}
 */
function structuralLines(lines) {
  const out = [];
  let blockBase = -1; // >=0 表示正处于块标量内部，其基准缩进
  lines.forEach((orig, idx) => {
    const lineNo = idx + 1;
    const rawHasTab = /\t/.test(orig);
    const code = stripComment(orig);
    const indent = code.match(/^ */)[0].length;

    if (blockBase >= 0) {
      // 块标量内部：空行或缩进大于基准 → 属于内容，整体跳过
      if (code.trim() === '' || indent > blockBase) return;
      blockBase = -1; // 回到结构区
    }

    if (rawHasTab && code.trim() !== '') {
      errors.push(`:${lineNo} 含 tab 缩进（YAML 禁止 tab 作结构缩进）`);
    }
    if (code.trim() === '') return;
    if (indent % 2 !== 0) {
      errors.push(`:${lineNo} 缩进 ${indent} 空格，非 2 的倍数`);
    }
    out.push({ indent, text: code, lineNo });

    // 该行开启块标量 → 记录基准缩进，其后内容不再参与检查
    if (/:\s*[|>][-+]?\d*\s*$/.test(code)) blockBase = indent;
  });
  return out;
}

function checkFile(file) {
  const rel = `.github/workflows/${file}`;
  const raw = readFileSync(resolve(dir, file), 'utf8');
  const lines = raw.split(/\r?\n/);

  // 第一遍：抽取结构行（错误前缀暂不带文件名，便于复用同一套消息）
  const savedErrors = errors.length;
  const nodes = structuralLines(lines);
  const relErrors = errors.splice(savedErrors).map((e) => `${rel}${e}`);

  // ---- 顶层 / jobs 层重复键 ----
  const seenTop = new Set();
  const seenJobs = new Set();
  let inJobs = false;
  for (const n of nodes) {
    const m = n.text.match(/^(\s*)([A-Za-z_][\w.-]*)\s*:/);
    if (!m) continue;
    const key = m[2];
    if (n.indent === 0) {
      inJobs = key === 'jobs';
      if (seenTop.has(key)) relErrors.push(`${rel}:${n.lineNo} 顶层重复键 "${key}"`);
      seenTop.add(key);
    } else if (inJobs && n.indent === 2) {
      if (seenJobs.has(key)) relErrors.push(`${rel}:${n.lineNo} jobs 层重复 job "${key}"`);
      seenJobs.add(key);
    }
  }

  if (!seenTop.has('jobs')) {
    relErrors.push(`${rel} 缺少顶层 jobs: 键`);
  } else if (seenJobs.size === 0) {
    relErrors.push(`${rel} 未定义任何 job`);
  }

  // ---- 每个 job：runs-on / steps；每个 step：uses 或 run ----
  for (const job of seenJobs) {
    const jobStart = nodes.find((n) => n.indent === 2 && n.text.trim().startsWith(`${job}:`));
    if (!jobStart) continue;
    // job 体 = 其后所有 indent>2 且仍在 jobs 层的节点，直到下一个 indent<=2
    const body = [];
    for (let i = nodes.indexOf(jobStart) + 1; i < nodes.length; i++) {
      const n = nodes[i];
      if (n.indent <= 2) break;
      body.push(n);
    }
    const has = (k) => body.some((n) => new RegExp(`^\\s{6}${k}\\s*:`).test(n.text) || new RegExp(`^\\s{4}${k}\\s*:`).test(n.text));

    if (!body.some((n) => /^\s*runs-on\s*:/.test(n.text))) {
      relErrors.push(`${rel} job "${job}" 缺少 runs-on`);
    }
    const stepsAt = body.findIndex((n) => /^\s*steps\s*:/.test(n.text));
    if (stepsAt < 0) {
      relErrors.push(`${rel} job "${job}" 缺少 steps`);
      continue;
    }
    const stepNodes = body.slice(stepsAt + 1).filter((n) => n.indent >= 6);
    let sawStep = false;
    let hasU = false;
    let hasR = false;
    const flush = (lineNo) => {
      if (sawStep && !hasU && !hasR) {
        relErrors.push(`${rel}:${lineNo} job "${job}" 存在既无 uses: 也无 run: 的空 step`);
      }
      sawStep = false;
      hasU = false;
      hasR = false;
    };
    for (const n of stepNodes) {
      if (/^\s*-\s/.test(n.text)) {
        flush(n.lineNo);
        sawStep = true;
        continue;
      }
      if (/^\s*uses\s*:/.test(n.text)) hasU = true;
      if (/^\s*run\s*:/.test(n.text)) hasR = true;
    }
    flush(stepNodes[stepNodes.length - 1]?.lineNo ?? 0);
  }

  errors.push(...relErrors);
}

const files = readdirSync(dir).filter((f) => /\.ya?ml$/.test(f));
if (files.length === 0) {
  console.error('FAIL: .github/workflows 下没有工作流文件');
  process.exit(1);
}
for (const f of files) checkFile(f);

if (errors.length > 0) {
  console.error(`工作流结构校验失败（${files.length} 个文件）：`);
  for (const e of errors) console.error(`  - ${e}`);
  process.exit(1);
}
console.log(`工作流结构校验通过：${files.length} 个文件（${files.join(' / ')}）`);