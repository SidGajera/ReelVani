import type { Metadata } from "next";
import { LegalDraftBanner, MarketingFooter, MarketingHeader } from "@/components/marketing/site-shell";
import { getMarketingMessages } from "@/i18n/marketing";
import { buildPageMetadata } from "@/lib/seo";

const t = getMarketingMessages("en");

export const metadata: Metadata = buildPageMetadata({
  title: t.meta.termsTitle,
  description: t.meta.termsDescription,
  path: "/terms",
});

export default function TermsPage() {
  return (
    <div className="min-h-dvh bg-bg text-ink">
      <MarketingHeader />
      <main id="main-content" className="mx-auto max-w-3xl px-4 py-12 sm:px-6">
        <LegalDraftBanner />
        <h1 className="font-heading text-4xl font-extrabold text-ink">Terms of Use (Draft)</h1>
        <div className="mt-6 space-y-6 text-sm leading-relaxed text-ink-2">
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">1. Service scope</h2>
            <p className="mt-2">
              ReelVani (by Gajera Innovations) provides non-destructive short-form video editing for local businesses.
              Nothing posts automatically to social media without your explicit action.
            </p>
          </section>
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">2. Your content and responsibility</h2>
            <p className="mt-2">
              You retain ownership of the videos, logos, and text you upload. You confirm you have the right to use all uploaded media.
              Policy Shield flags common risky claims, unlicensed music, and customer-blame wording as guidance only and does not replace legal advice.
            </p>
          </section>
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">3. Acceptable use</h2>
            <p className="mt-2">
              Do not upload unlawful content, malware, deceptive impersonations, or copyrighted music without a licence.
              We may suspend accounts that abuse uploads, rate limits, or payment systems.
            </p>
          </section>
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">4. Governing law</h2>
            <p className="mt-2">
              Subject to the laws of India. Final jurisdiction city and dispute terms to be confirmed by counsel before launch.
            </p>
          </section>
        </div>
      </main>
      <MarketingFooter />
    </div>
  );
}
