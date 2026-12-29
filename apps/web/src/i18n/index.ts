import { en } from "./en";
import { gu } from "./gu";
import { hi } from "./hi";
import { mr } from "./mr";
import type { Locale, Messages } from "./types";

export type { Locale, Messages, ToneOption } from "./types";

export const DEFAULT_LOCALE: Locale = "en";

export const LOCALES: readonly Locale[] = ["gu", "hi", "mr", "en"] as const;

export const MESSAGES: Record<Locale, Messages> = {
  gu,
  hi,
  mr,
  en,
};

export function getMessages(locale: Locale = DEFAULT_LOCALE): Messages {
  return MESSAGES[locale] ?? MESSAGES[DEFAULT_LOCALE];
}

export function formatMessage(
  template: string,
  values: Record<string, string | number>,
): string {
  return template.replace(/\{(\w+)\}/g, (match, key: string) =>
    Object.prototype.hasOwnProperty.call(values, key) ? String(values[key]) : match,
  );
}

export function fontClassForLocale(locale: Locale): string {
  if (locale === "gu") return "font-gu";
  if (locale === "hi" || locale === "mr") return "font-devanagari";
  return "font-body";
}
