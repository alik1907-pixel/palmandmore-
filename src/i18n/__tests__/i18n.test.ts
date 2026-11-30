import en from '../locales/en';
import tr from '../locales/tr';
import { pickDeviceLanguage, upperForLanguage } from '..';

type Tree = { [k: string]: string | Tree };

function flatten(tree: Tree, prefix = ''): Record<string, string> {
  return Object.entries(tree).reduce<Record<string, string>>((acc, [k, v]) => {
    const key = prefix ? `${prefix}.${k}` : k;
    return typeof v === 'string' ? { ...acc, [key]: v } : { ...acc, ...flatten(v, key) };
  }, {});
}

const placeholders = (s: string) => (s.match(/{{\s*\w+\s*}}/g) ?? []).sort();

describe('çeviriler', () => {
  const flatTr = flatten(tr as Tree);
  const flatEn = flatten(en as Tree);

  test('TR ve EN aynı anahtarlara sahip', () => {
    expect(Object.keys(flatEn).sort()).toEqual(Object.keys(flatTr).sort());
  });

  test('hiçbir metin boş değil', () => {
    for (const [k, v] of [...Object.entries(flatTr), ...Object.entries(flatEn)]) {
      expect({ k, ok: v.trim().length > 0 }).toEqual({ k, ok: true });
    }
  });

  test('değişkenler ({{x}}) iki dilde aynı', () => {
    for (const key of Object.keys(flatTr)) {
      expect({ key, p: placeholders(flatEn[key]) }).toEqual({ key, p: placeholders(flatTr[key]) });
    }
  });
});

describe('cihaz dili seçimi', () => {
  test.each([
    [['tr'], 'tr'],
    [['TR'], 'tr'],
    [['en'], 'en'],
    [['de', 'tr'], 'tr'],
    [['de'], 'en'],
    [[null, undefined], 'en'],
    [[], 'en'],
  ] as const)('%j → %s', (codes, expected) => {
    expect(pickDeviceLanguage([...codes])).toBe(expected);
  });
});

test('Türkçe büyük harf dönüşümü noktalı İ kullanır', () => {
  expect(upperForLanguage('Giyildi', 'tr')).toBe('GİYİLDİ');
  expect(upperForLanguage('Deneme', 'tr')).toBe('DENEME');
  expect(upperForLanguage('Worn', 'en')).toBe('WORN');
});
