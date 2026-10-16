// src/theme/useTheme.ts v1.8.167
// 主题上下文与 hook（对齐 AppThemeMode）：纯数据/逻辑，供 ThemeProvider 组装。
import { createContext, useContext } from 'react';

/** 主题名（对齐 lib/models/app_prefs.dart AppThemeMode）。 */
export type ThemeName = 'dark' | 'light' | 'highContrast';

/** 三套主题清单。 */
export const THEME_NAMES: readonly ThemeName[] = ['dark', 'light', 'highContrast'];

export interface ThemeContextValue {
  theme: ThemeName;
  setTheme: (theme: ThemeName) => void;
}

/** 主题上下文（ThemeProvider 注入）。 */
export const ThemeContext = createContext<ThemeContextValue | null>(null);

/** 读取主题上下文（无 Provider 时抛错）。 */
export function useTheme(): ThemeContextValue {
  const ctx = useContext(ThemeContext);
  if (!ctx) {
    throw new Error('useTheme 必须在 ThemeProvider 内使用');
  }
  return ctx;
}
