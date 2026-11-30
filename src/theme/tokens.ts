// Tasarım jetonları — docs/TASARIM.md ile birebir aynı tutulmalı.
// Kodda asla sabit renk yazılmaz; her zaman bu jetonlar kullanılır.

export type ColorScheme = 'light' | 'dark';

export type ColorTokens = {
  bg: string;
  surface: string;
  surfaceMuted: string;
  ink: string;
  inkMuted: string;
  border: string;
  primary: string;
  onPrimary: string;
  /** Sadece "Giyildi" (gerçek fotoğraf) anlamında kullanılır. */
  worn: string;
  onWorn: string;
  /** Sadece "Deneme" (AI) anlamında kullanılır. */
  tryon: string;
  onTryon: string;
  streak: string;
  danger: string;
  overlay: string;
};

export const colors: Record<ColorScheme, ColorTokens> = {
  light: {
    bg: '#FAF7F2',
    surface: '#FFFFFF',
    surfaceMuted: '#F1ECE4',
    ink: '#161412',
    inkMuted: '#6B645B',
    border: '#E4DDD2',
    primary: '#C2412D',
    onPrimary: '#FFFFFF',
    worn: '#17784D',
    onWorn: '#FFFFFF',
    tryon: '#6C4CF0',
    onTryon: '#FFFFFF',
    streak: '#F59E0B',
    danger: '#C62828',
    overlay: 'rgba(22,20,18,0.55)',
  },
  dark: {
    bg: '#121110',
    surface: '#1C1A18',
    surfaceMuted: '#262320',
    ink: '#F5F1EA',
    inkMuted: '#A39B90',
    border: '#34302B',
    primary: '#F06A53',
    onPrimary: '#121110',
    worn: '#3FBF84',
    onWorn: '#121110',
    tryon: '#9479FF',
    onTryon: '#121110',
    streak: '#FBBF24',
    danger: '#EF5350',
    overlay: 'rgba(0,0,0,0.6)',
  },
};

export const spacing = { xs: 4, s: 8, m: 12, l: 16, xl: 24, xxl: 32, xxxl: 48 } as const;

export const radius = { button: 14, card: 20, image: 16, pill: 999 } as const;

/** En küçük dokunma alanı (px). */
export const minTouch = 44;

export const fonts = {
  display: 'Fraunces_600SemiBold',
  body: 'Inter_400Regular',
  bodyMedium: 'Inter_500Medium',
  bodyBold: 'Inter_600SemiBold',
  heavy: 'Inter_700Bold',
} as const;

export const typography = {
  title: { fontFamily: fonts.display, fontSize: 28, lineHeight: 34 },
  section: { fontFamily: fonts.display, fontSize: 20, lineHeight: 26 },
  body: { fontFamily: fonts.body, fontSize: 16, lineHeight: 24 },
  bodyStrong: { fontFamily: fonts.bodyBold, fontSize: 16, lineHeight: 24 },
  small: { fontFamily: fonts.bodyMedium, fontSize: 13, lineHeight: 18 },
  badge: { fontFamily: fonts.heavy, fontSize: 11, lineHeight: 14, letterSpacing: 0.4 },
  counter: { fontFamily: fonts.heavy, fontSize: 15, lineHeight: 20, fontVariant: ['tabular-nums'] as const },
} as const;

export type TypographyVariant = keyof typeof typography;
