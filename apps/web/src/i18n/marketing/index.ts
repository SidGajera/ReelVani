import { marketingEn, type MarketingMessages } from "./en";

export type MarketingLocale = "en";

const CATALOG: Record<MarketingLocale, MarketingMessages> = {
  en: marketingEn,
};

export function getMarketingMessages(locale: MarketingLocale = "en"): MarketingMessages {
  return CATALOG[locale] ?? marketingEn;
}

export type { MarketingMessages };
