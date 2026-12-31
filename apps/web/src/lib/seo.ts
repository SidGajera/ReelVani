import type { Metadata } from "next";
import { env } from "./env";

export function buildPageMetadata(opts: {
  title: string;
  description: string;
  path: string;
  noIndex?: boolean;
}): Metadata {
  const base = env.NEXT_PUBLIC_SITE_URL.replace(/\/$/, "");
  const canonical = `${base}${opts.path === "/" ? "" : opts.path}`;
  return {
    title: opts.title,
    description: opts.description,
    alternates: {
      canonical,
      // Emit hreflang only for languages actually shipped on the marketing site (English).
      languages: {
        en: canonical,
        "x-default": canonical,
      },
    },
    openGraph: {
      title: opts.title,
      description: opts.description,
      url: canonical,
      siteName: "ReelVani",
      locale: "en_IN",
      type: "website",
    },
    twitter: {
      card: "summary_large_image",
      title: opts.title,
      description: opts.description,
    },
    robots: opts.noIndex ? { index: false, follow: false } : { index: true, follow: true },
  };
}
