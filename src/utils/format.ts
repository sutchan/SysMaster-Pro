// src/utils/format.ts v1.8.170
// 数值格式化（对齐 lib/utils/format.dart）：缺测 = null ⇒ 渲染「未接入」，不编 0。
// T-19/T-21 红线：非空字段会在类型层迫使调用方编造数字，故 null 必须如实透传。
export function fmtGB(v: number | null | undefined): string {
  if (v === null || v === undefined || Number.isNaN(v)) return '未接入';
  return `${v.toFixed(2)} GB`;
}

export function fmtMB(v: number | null | undefined): string {
  if (v === null || v === undefined || Number.isNaN(v)) return '未接入';
  return `${v.toFixed(0)} MB`;
}

export function fmtPercent(v: number | null | undefined): string {
  if (v === null || v === undefined || Number.isNaN(v)) return '未接入';
  return `${v.toFixed(1)}%`;
}

export function fmtGHz(v: number | null | undefined): string {
  if (v === null || v === undefined || Number.isNaN(v)) return '未接入';
  return `${v.toFixed(2)} GHz`;
}

export function fmtCores(usages: number[] | undefined): string {
  if (!usages || usages.length === 0) return '未接入';
  return `${usages.length} 核`;
}

export function fmtBytes(bytes: number | null | undefined): string {
  if (bytes === null || bytes === undefined || Number.isNaN(bytes as number)) return '未接入';
  const b = Number(bytes);
  if (b >= 1e9) return `${(b / 1e9).toFixed(2)} GB`;
  if (b >= 1e6) return `${(b / 1e6).toFixed(1)} MB`;
  return `${b} B`;
}
