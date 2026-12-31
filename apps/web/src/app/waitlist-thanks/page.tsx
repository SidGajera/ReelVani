import type { Metadata } from "next";
import Link from "next/link";
import { MarketingFooter, MarketingHeader } from "@/components/marketing/site-shell";
import { getMarketingMessages } from "@/i18n/marketing";
import { routes } from "@/lib/routes";
import { buildPageMetadata } from "@/lib/seo";

const t = getMarketingMessages("en");

export const metadata: Metadata = buildPageMetadata({
  title: t.meta.thanksTitle,
  description: t.meta.thanksDescription,
  path: "/waitlist-thanks",
  noIndex: true,
});

export default function WaitlistThanksPage() {
  return (
    <div className="min-h-dvh bg-bg text-ink">
      <MarketingHeader />
      <main id="main-content" className="mx-auto max-w-xl px-4 py-20 text-center sm:px-6">
        <div className="card-surface p-8">
          <span className="inline-flex h-12 w-12 items-center justify-center rounded-full bg-ok-soft text-lg font-extrabold text-ok">
            OK
          </span>
          <h1 className="mt-4 font-heading text-3xl font-extrabold text-ink">{t.thanks.title}</h1>
          <p className="mt-3 text-base text-ink-2">{t.thanks.body}</p>
          <p className="mt-4 text-sm text-ink-3">{t.brand.reassurance}</p>
          <div className="mt-8 flex flex-wrap justify-center gap-3">
            <Link
              href={routes.home}
              className="inline-flex min-h-[44px] items-center justify-center rounded-xl bg-brand px-6 text-sm font-bold text-surface hover:bg-brand-hover focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ink"
            >
              {t.thanks.backHome}
            </Link>
            <Link
              href={routes.howItWorks}
              className="inline-flex min-h-[44px] items-center justify-center rounded-xl border border-ink bg-surface px-6 text-sm font-bold text-ink hover:bg-bg focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
            >
              {t.thanks.seeHow}
            </Link>
          </div>
        </div>
      </main>
      <MarketingFooter />
    </div>
  );
}
