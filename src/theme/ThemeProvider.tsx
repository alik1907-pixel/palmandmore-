import { createContext, useContext, type ReactNode } from 'react';
import { useColorScheme } from 'react-native';

import { colors, type ColorScheme, type ColorTokens } from './tokens';

type Theme = { scheme: ColorScheme; colors: ColorTokens };

const ThemeContext = createContext<Theme>({ scheme: 'light', colors: colors.light });

export function ThemeProvider({ children, scheme }: { children: ReactNode; scheme?: ColorScheme }) {
  const system = useColorScheme();
  const active: ColorScheme = scheme ?? (system === 'dark' ? 'dark' : 'light');
  return (
    <ThemeContext.Provider value={{ scheme: active, colors: colors[active] }}>{children}</ThemeContext.Provider>
  );
}

export function useTheme(): Theme {
  return useContext(ThemeContext);
}
