// src/screens/PlaceholderScreen.tsx v1.8.167
// 路由占位屏（M-03）：M-16~M-19 逐屏替换为真实实现。
import type { AppPath } from '../nav';

export interface PlaceholderScreenProps {
  /** 屏幕显示名 */
  readonly title: string;
  /** 当前路由路径（占位说明用） */
  readonly path: AppPath;
}

/** 渲染未接入的占位屏，如实标注「未接入」而非编造数据。 */
export function PlaceholderScreen({ title, path }: PlaceholderScreenProps) {
  return (
    <section className="screen-placeholder" data-testid={`screen${path}`}>
      <h1>{title}</h1>
      <p className="screen-placeholder__note">未接入（M-03 骨架占位）</p>
    </section>
  );
}
