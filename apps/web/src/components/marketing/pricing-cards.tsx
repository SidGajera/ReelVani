import Link from "next/link";
import { getMarketingMessages } from "@/i18n/marketing";
import type { PlansListResponse } from "@/lib/api-client";

const FALLBACK_PLANS: PlansListResponse = {
  billing_enabled: false,
  items: [
    {
      code: "free",
      monthly_videos: 3,
      watermark_free: false,
      max_minutes_per_video: 3,
      price_paise_placeholder: 0,
      currency: "INR",
    },
    {
      code: "studio",
      monthly_videos: null,
      watermark_free: true,
      max_minutes_per_video: 3,
      price_paise_placeholder: 0,
      currency: "INR",
    },
  ],
};

function formatPrice(paise: number, fallbackLabel: string): string {
  if (!paise || paise <= 0) return fallbackLabel;
  const rupees = Math.round(paise / 100);
  return `Rs ${rupees}/month`;
}

export function PricingCards({
  plansData,
  ctaHref = "/#waitlist",
  playStoreUrl = "",
}: {
  plansData: PlansListResponse | null;
  ctaHref?: string;
  playStoreUrl?: string;
}) {
  const t = getMarketingMessages("en");
  const data = plansData ?? FALLBACK_PLANS;

  return (
    <div>
      {!data.billing_enabled ? (
        <p className="mb-6 text-center text-sm font-medium text-ink-2">{t.pricing.billingOffNote}</p>
      ) : null}
      <div className="grid gap-6 md:grid-cols-2">
        {data.items.map((plan) => {
          const isStudio = plan.code === "studio";
          const title = plan.code === "free" ? t.pricing.freeName : t.pricing.studioName;
          const quotaText =
            plan.monthly_videos === null
              ? t.pricing.unlimitedVideos
              : `${plan.monthly_videos} ${t.pricing.videosPerMonth}`;
          const watermarkText = plan.watermark_free ? t.pricing.watermarkFree : t.pricing.watermarked;
          const priceLabel =
            plan.code === "free"
              ? "Rs 0"
              : formatPrice(plan.price_paise_placeholder, t.pricing.pricePlaceholder);
          return (
            <div
              key={plan.code}
              className={`card-surface flex flex-col justify-between p-6 sm:p-8 ${
                isStudio ? "border-accent/40 ring-1 ring-accent/20" : ""
              }`}
            >
              <div>
                <div className="flex items-center justify-between gap-2">
                  <h3 className="font-heading text-xl font-extrabold text-ink">{title}</h3>
                  {isStudio ? (
                    <span className="rounded-full bg-accent-soft px-3 py-1 text-xs font-bold text-accent">
                      Studio
                    </span>
                  ) : null}
                </div>
                <p className="mt-3 font-heading text-2xl font-extrabold text-ink">{priceLabel}</p>
                <ul className="mt-5 space-y-2.5 text-sm text-ink-2">
                  <li>{quotaText}</li>
                  <li>{watermarkText}</li>
                  <li>Up to {plan.max_minutes_per_video} minutes per source clip</li>
                  <li>Gujarati, Hindi, Marathi, and English captions</li>
                </ul>
              </div>
              <div className="mt-6">
                {playStoreUrl ? (
                  <a
                    href={playStoreUrl}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex min-h-[44px] w-full items-center justify-center rounded-xl border border-ink bg-surface px-4 text-sm font-bold text-ink hover:bg-bg focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
                  >
                    {t.hero.playStoreBadge}
                  </a>
                ) : (
                  <Link
                    href={ctaHref}
                    className="inline-flex min-h-[44px] w-full items-center justify-center rounded-xl border border-ink bg-surface px-4 text-sm font-bold text-ink hover:bg-bg focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
                  >
                    {t.pricing.cta}
                  </Link>
                )}
              </div>
            </div>
          );
        })}
      </div>
      <p className="mt-4 text-center text-xs text-ink-3">
        {plansData ? t.pricing.liveSourceNote : t.pricing.pilotNote}
      </p>
    </div>
  );
}
