// src/screens/Cleaner.tsx v1.8.171
// C 盘瘦身与清理（M-17）：回收站软删 + 内存整理 + 大文件透视；真实进度，无伪进度动画。
import { useEffect } from 'react';
import { useSystemStore } from '../stores/system';
import { fmtBytes, fmtGB } from '../utils/format';

export function Cleaner() {
  const {
    cleanResult,
    cleanLoading,
    trimResult,
    trimLoading,
    runClean,
    runTrim,
    largeFiles,
    largeFileLoading,
    largeFileProgress,
    largeFileError,
    loadLargeFiles,
  } = useSystemStore();

  useEffect(() => {
    void loadLargeFiles();
  }, [loadLargeFiles]);

  return (
    <section className="screen" data-testid="screen/cleaner">
      <h1>C 盘瘦身与清理</h1>

      <div className="row">
        <button type="button" className="btn" onClick={() => void runClean()} disabled={cleanLoading}>
          {cleanLoading ? '清理中…' : '回收站软删清理'}
        </button>
        <button type="button" className="btn" onClick={() => void runTrim()} disabled={trimLoading}>
          {trimLoading ? '整理中…' : '内存工作集整理'}
        </button>
      </div>

      {cleanResult && (
        <p className="screen-note">
          清理 {cleanResult.fileCount} 项 · {fmtBytes(cleanResult.cleanedBytes)} · {cleanResult.message}
        </p>
      )}
      {trimResult && (
        <p className="screen-note">
          整理 {trimResult.trimmedCount} 进程 · 释放 {fmtGB(trimResult.freedMb / 1024)} · {trimResult.message}
        </p>
      )}

      <h2>超大文件透视（≥1GB）</h2>
      {largeFileLoading && (
        <p className="screen-note">枚举中… 已扫描 {largeFileProgress} 个文件</p>
      )}
      {largeFileError && <p className="screen-error" role="alert">{largeFileError}</p>}
      <table className="data-table">
        <thead>
          <tr>
            <th>名称</th>
            <th>路径</th>
            <th>大小</th>
            <th>分类</th>
            <th>修改时间</th>
          </tr>
        </thead>
        <tbody>
          {largeFiles.map((f) => (
            <tr key={f.path}>
              <td>{f.name}</td>
              <td className="cell-mono">{f.path}</td>
              <td>{fmtGB(f.sizeGB)}</td>
              <td>{f.category}</td>
              <td>{f.lastModified}</td>
            </tr>
          ))}
          {!largeFileLoading && largeFiles.length === 0 && (
            <tr><td colSpan={5} className="screen-note">未接入</td></tr>
          )}
        </tbody>
      </table>
    </section>
  );
}
