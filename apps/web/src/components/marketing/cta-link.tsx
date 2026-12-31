"use client";

import { getMarketingMessages } from "@/i18n/marketing";
import { sendMarketingEvent } from "@/lib/api-client";

export function HeroCtaButton({
  href = "#waitlist",
  label,
  eventLabel = "hero_waitlist",
}: {
  href?: string;
  label?: string;
  eventLabel?: string;
}) {
  const t = getMarketingMessages("en");
  return (
    <a
      href={href}
      onClick={() => {
        void sendMarketingEvent({
          event_name: "cta_click",
          path: typeof window !== "undefined" ? window.location.pathname : "/",
          label: eventLabel,
        });
      }}
      className="inline-flex min-h-[48px] items-center justify-center rounded-xl bg-brand px-7 text-base font-bold text-surface shadow-sm transition hover:bg-brand-hover focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ink"
    >
      {label ?? t.hero.primaryCta}
    </a>
  );
}
