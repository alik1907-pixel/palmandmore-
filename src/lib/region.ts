// Ülkeye göre para birimi, beden sistemi ve boy birimi varsayılanları (PRD madde 12).
// Kullanıcı ayarlardan değiştirebilir; bunlar sadece başlangıç değerleri.

export type SizeSystem = 'EU' | 'US' | 'UK';
export type HeightUnit = 'cm' | 'ft_in';

export type RegionDefaults = {
  currency: string;
  sizeSystem: SizeSystem;
  heightUnit: HeightUnit;
};

const EURO_COUNTRIES = new Set([
  'AT', 'BE', 'CY', 'DE', 'EE', 'ES', 'FI', 'FR', 'GR', 'HR', 'IE', 'IT', 'LT', 'LU', 'LV', 'MT', 'NL', 'PT', 'SI', 'SK', 'BG',
]);

export function getRegionDefaults(countryCode: string | null | undefined): RegionDefaults {
  const c = (countryCode ?? '').toUpperCase();
  if (c === 'TR') return { currency: 'TRY', sizeSystem: 'EU', heightUnit: 'cm' };
  if (c === 'US') return { currency: 'USD', sizeSystem: 'US', heightUnit: 'ft_in' };
  if (c === 'GB') return { currency: 'GBP', sizeSystem: 'UK', heightUnit: 'ft_in' };
  if (EURO_COUNTRIES.has(c)) return { currency: 'EUR', sizeSystem: 'EU', heightUnit: 'cm' };
  return { currency: 'USD', sizeSystem: 'EU', heightUnit: 'cm' };
}

export function formatPrice(amount: number, currency: string, language: string): string {
  const locale = language === 'tr' ? 'tr-TR' : 'en-US';
  return new Intl.NumberFormat(locale, { style: 'currency', currency, maximumFractionDigits: 2 }).format(amount);
}

/** Santimetreyi ayak/inç gösterimine çevirir (ör. 178 → 5′10″). */
export function cmToFeetInches(cm: number): { feet: number; inches: number } {
  const totalInches = Math.round(cm / 2.54);
  return { feet: Math.floor(totalInches / 12), inches: totalInches % 12 };
}
