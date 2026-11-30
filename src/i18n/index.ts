import i18n from 'i18next';
import { initReactI18next } from 'react-i18next';
import { getLocales } from 'expo-localization';

import en from './locales/en';
import tr from './locales/tr';

export const SUPPORTED_LANGUAGES = ['tr', 'en'] as const;
export type Language = (typeof SUPPORTED_LANGUAGES)[number];

/** Cihaz diline göre başlangıç dili: Türkçe ise tr, değilse en. */
export function pickDeviceLanguage(languageCodes: (string | null | undefined)[]): Language {
  for (const code of languageCodes) {
    const c = code?.toLowerCase();
    if (c && (SUPPORTED_LANGUAGES as readonly string[]).includes(c)) return c as Language;
  }
  return 'en';
}

export function initI18n(language?: Language) {
  const lng = language ?? pickDeviceLanguage(getLocales().map((l) => l.languageCode));
  if (!i18n.isInitialized) {
    // i18next varsayılan örneği bilerek kullanılıyor (react-i18next ona bağlanır).
    // eslint-disable-next-line import/no-named-as-default-member
    void i18n.use(initReactI18next).init({
      resources: { tr: { translation: tr }, en: { translation: en } },
      lng,
      fallbackLng: 'en',
      interpolation: { escapeValue: false },
      returnNull: false,
    });
  }
  return i18n;
}

/** Dile duyarlı büyük harf: Türkçede "i" → "İ". */
export function upperForLanguage(text: string, language: string): string {
  return text.toLocaleUpperCase(language === 'tr' ? 'tr-TR' : 'en-US');
}

export default i18n;
