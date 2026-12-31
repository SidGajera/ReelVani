import type { Metadata } from "next";
import { PricingCards } from "@/components/marketing/pricing-cards";
import { MarketingFooter, MarketingHeader } from "@/components/marketing/site-shell";
import { WaitlistForm } from "@/components/marketing/waitlist-form";
import { getMarketingMessages } from "@/i18n/marketing";
import { fetchPublicPlansServer } from "@/lib/api-client";
import { env } from "@/lib/env";
import { buildPageMetadata } from "@/lib/seo";

const t = getMarketingMessages("en");

export const metadata: Metadata = buildPageMetadata({
  title: t.meta.pricingTitle,
  description: t.meta.pricingDescription,
  path: "/pricing",
});

export default async function PricingPage() {
  const plansData = await fetchPublicPlansServer();
  const playStoreUrl = (env.NEXT_PUBLIC_PLAY_STORE_URL ?? "").trim();

  return (
    <div className="min-h-dvh bg-bg text-ink">
      <MarketingHeader />
      <main id="main-content" className="mx-auto max-w-5xl px-4 py-12 sm:px-6 sm:py-16">
        <div className="mx-auto mb-10 max-w-2xl text-center">
          <h1 className="font-heading text-4xl font-extrabold text-ink">{t.pricing.title}</h1>
          <p className="mt-3 text-base text-ink-2">{t.pricing.lead}</p>
        </div>
        <PricingCards plansData={plansData} ctaHref="#waitlist" playStoreUrl={playStoreUrl} />
        <section id="waitlist" className="mt-16 text-center">
          <h2 className="font-heading text-2xl font-extrabold text-ink">{t.waitlist.title}</h2>
          <p className="mx-auto mt-2 max-w-xl text-sm text-ink-2">{t.waitlist.lead}</p>
          <div className="mt-6">
            <WaitlistForm sourcePath="/pricing" />
          </div>
        </section>
      </main>
      <MarketingFooter />
    </div>
  );
}
