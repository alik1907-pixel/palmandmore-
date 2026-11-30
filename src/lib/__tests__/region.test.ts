import { cmToFeetInches, formatPrice, getRegionDefaults } from '../region';

describe('ülke varsayılanları', () => {
  test.each([
    ['TR', { currency: 'TRY', sizeSystem: 'EU', heightUnit: 'cm' }],
    ['tr', { currency: 'TRY', sizeSystem: 'EU', heightUnit: 'cm' }],
    ['US', { currency: 'USD', sizeSystem: 'US', heightUnit: 'ft_in' }],
    ['GB', { currency: 'GBP', sizeSystem: 'UK', heightUnit: 'ft_in' }],
    ['DE', { currency: 'EUR', sizeSystem: 'EU', heightUnit: 'cm' }],
    ['JP', { currency: 'USD', sizeSystem: 'EU', heightUnit: 'cm' }],
    [null, { currency: 'USD', sizeSystem: 'EU', heightUnit: 'cm' }],
  ])('%s', (country, expected) => {
    expect(getRegionDefaults(country)).toEqual(expected);
  });
});

test('fiyat yerel biçimde gösterilir', () => {
  const trPrice = formatPrice(1299.9, 'TRY', 'tr');
  expect(trPrice).toContain('1.299,9');
  expect(trPrice).toContain('₺');
  expect(formatPrice(49.5, 'USD', 'en')).toBe('$49.50');
});

test('cm → ayak/inç', () => {
  expect(cmToFeetInches(178)).toEqual({ feet: 5, inches: 10 });
  expect(cmToFeetInches(152.4)).toEqual({ feet: 5, inches: 0 });
});
