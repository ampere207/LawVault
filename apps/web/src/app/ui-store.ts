import { create } from 'zustand';
import { createJSONStorage, persist } from 'zustand/middleware';

export type ThemeMode = 'dark' | 'light';

interface UiState {
  theme: ThemeMode;
  navCollapsed: boolean;
  /** Copilot side panel (⌘J); open state only, never the conversation. */
  copilotOpen: boolean;
  setTheme: (t: ThemeMode) => void;
  toggleTheme: () => void;
  toggleNav: () => void;
  setCopilotOpen: (open: boolean) => void;
  toggleCopilot: () => void;
}

/**
 * UI-only state (spec §19.10). Only display preferences are persisted — never tokens or user data.
 */
export const useUi = create<UiState>()(
  persist(
    (set) => ({
      theme: 'dark',
      navCollapsed: false,
      setTheme: (theme) => set({ theme }),
      toggleTheme: () => set((s) => ({ theme: s.theme === 'dark' ? 'light' : 'dark' })),
      toggleNav: () => set((s) => ({ navCollapsed: !s.navCollapsed })),
      copilotOpen: false,
      setCopilotOpen: (copilotOpen) => set({ copilotOpen }),
      toggleCopilot: () => set((s) => ({ copilotOpen: !s.copilotOpen })),
    }),
    {
      name: 'lv-ui-prefs',
      storage: createJSONStorage(() => localStorage),
      partialize: (s) => ({ theme: s.theme, navCollapsed: s.navCollapsed }),
    },
  ),
);
