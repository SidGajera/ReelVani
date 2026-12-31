import type { Metadata } from "next";
import { LegalDraftBanner, MarketingFooter, MarketingHeader } from "@/components/marketing/site-shell";
import { getMarketingMessages } from "@/i18n/marketing";
import { buildPageMetadata } from "@/lib/seo";

const t = getMarketingMessages("en");

export const metadata: Metadata = buildPageMetadata({
  title: t.meta.refundTitle,
  description: t.meta.refundDescription,
  path: "/refund-policy",
});

export default function RefundPolicyPage() {
  return (
    <div className="min-h-dvh bg-bg text-ink">
      <MarketingHeader />
      <main id="main-content" className="mx-auto max-w-3xl px-4 py-12 sm:px-6">
        <LegalDraftBanner />
        <h1 className="font-heading text-4xl font-extrabold text-ink">Refund Policy (Draft)</h1>
        <div className="mt-6 space-y-6 text-sm leading-relaxed text-ink-2">
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">1. Pilot period</h2>
            <p className="mt-2">
              Paid billing is switched off during the early-access pilot. No payment is collected when joining the waitlist or using pilot access.
            </p>
          </section>
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">2. Subscriptions and cancellation</h2>
            <p className="mt-2">
              Once paid Studio plans launch, billing uses Razorpay hosted checkout (no card data touches ReelVani servers).
              You may cancel anytime before the next renewal date to stop future charges.
            </p>
          </section>
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">3. Refund window (to be confirmed by counsel)</h2>
            <p className="mt-2">
              Duplicate charges or billing errors are refunded promptly after verification. Final monthly refund eligibility window
              and GST credit-note workflow will be published here before paid billing is enabled.
            </p>
          </section>
        </div>
      </main>
      <MarketingFooter />
    </div>
  );
}
