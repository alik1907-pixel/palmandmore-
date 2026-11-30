import { contrastRatio } from '../contrast';
import { colors, type ColorScheme, type ColorTokens } from '../tokens';

// Metin / zemin çiftleri — WCAG AA normal metin için en az 4.5:1.
const PAIRS: [keyof ColorTokens, keyof ColorTokens][] = [
  ['ink', 'bg'],
  ['ink', 'surface'],
  ['ink', 'surfaceMuted'],
  ['inkMuted', 'bg'],
  ['inkMuted', 'surface'],
  ['inkMuted', 'surfaceMuted'],
  ['onPrimary', 'primary'],
  ['primary', 'surface'],
  ['onWorn', 'worn'],
  ['onTryon', 'tryon'],
  ['danger', 'bg'],
  ['surface', 'danger'],
];

describe.each<ColorScheme>(['light', 'dark'])('%s tema kontrastı', (scheme) => {
  test.each(PAIRS)('%s / %s en az 4.5:1', (fg, bg) => {
    expect(contrastRatio(colors[scheme][fg], colors[scheme][bg])).toBeGreaterThanOrEqual(4.5);
  });
});

test('kontrast hesabı bilinen değerleri verir', () => {
  expect(contrastRatio('#000000', '#FFFFFF')).toBeCloseTo(21, 5);
  expect(contrastRatio('#777777', '#777777')).toBeCloseTo(1, 5);
});

test('Giyildi ve Deneme renkleri birbirinden ve ana renkten farklı', () => {
  for (const scheme of ['light', 'dark'] as const) {
    const c = colors[scheme];
    expect(new Set([c.worn, c.tryon, c.primary]).size).toBe(3);
  }
});
