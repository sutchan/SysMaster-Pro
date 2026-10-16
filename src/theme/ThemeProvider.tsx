// src/theme/ThemeProvider.tsx v1.8.167
// 主题提供者（M-03）：三套主题切换并写入 <html data-theme>（对齐 AppThemeMode）。
import { useEffect, useMemo, useState } from 'react';
import { ThemeContext, type ThemeContextValue, type ThemeName } from './useTheme';
import './tokens.css';

/** 应用主题 Provider：切换 <html data-theme> 并广播给子树。 */
export function ThemeProvider({ children }: { children: React.ReactNode }) {
  const [theme, setTheme] = useState<ThemeName>('dark');

  useEffect(() => {
    document.documentElement.dataset.theme = theme;
  }, [theme]);

  const value = useMemo<ThemeContextValue>(
    () => ({ theme, setTheme }),
    [theme],
  );

  return <ThemeContext.Provider value={value}>{children}</ThemeContext.Provider>;
}
