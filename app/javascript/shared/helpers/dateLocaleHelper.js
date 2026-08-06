import {
  arSA,
  ca,
  cs,
  da,
  de,
  el,
  enUS,
  es,
  et,
  faIR,
  fi,
  fr,
  he,
  hi,
  hu,
  id,
  is,
  it,
  ja,
  ko,
  lt,
  lv,
  nb,
  nl,
  pl,
  pt,
  ptBR,
  ro,
  ru,
  sk,
  sr,
  sv,
  ta,
  th,
  tr,
  uk,
  uz,
  vi,
  zhCN,
  zhTW,
} from 'date-fns/locale';

const localeMap = {
  ar: arSA,
  ca,
  cs,
  da,
  de,
  el,
  en: enUS,
  en_US: enUS,
  es,
  et,
  fa: faIR,
  fa_IR: faIR,
  fi,
  fr,
  he,
  hi,
  hu,
  id,
  is,
  it,
  ja,
  ko,
  lt,
  lv,
  ml: enUS,
  nb,
  nl,
  no: nb,
  pl,
  pt,
  pt_BR: ptBR,
  ro,
  ru,
  sk,
  sr,
  sv,
  ta,
  th,
  tr,
  uk,
  uz,
  vi,
  zh_CN: zhCN,
  zh_TW: zhTW,
};

// Stores the active app locale code (e.g. 'vi', 'pt_BR') for Intl APIs
let currentAppLocale = 'en';

// Stores the active date-fns locale object
let currentDateLocale = enUS;

const normalizeLocaleCode = localeCode =>
  String(localeCode || '')
    .toLowerCase()
    .replace(/-/g, '_');

/**
 * Registers the active app locale so date formatting helpers pick up the
 * matching date-fns / Intl locale. Falls back to English for unsupported codes.
 */
export const setDateFnsLocale = (localeCode = '') => {
  const normalized = normalizeLocaleCode(localeCode);
  currentAppLocale = normalized;
  currentDateLocale = localeMap[normalized] || enUS;
};

/** Returns the active date-fns locale object (defaults to enUS). */
export const getDateFnsLocale = () => currentDateLocale;

/** Returns a BCP-47 tag for the active locale, usable with Intl APIs. */
export const getIntlLocale = () =>
  currentAppLocale.replace(/_/g, '-') || 'en';
