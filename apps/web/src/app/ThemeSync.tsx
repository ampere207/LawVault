import { useEffect } from 'react';
import { useUi } from './ui-store';

/** Mirrors the theme preference onto <html data-theme>. */
export function ThemeSync() {
  const theme = useUi((s) => s.theme);
  useEffect(() => {
    document.documentElement.dataset.theme = theme;
  }, [theme]);
  return null;
}
