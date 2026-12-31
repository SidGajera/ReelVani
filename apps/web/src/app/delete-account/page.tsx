import type { Metadata } from "next";
import Link from "next/link";
import { MarketingFooter, MarketingHeader } from "@/components/marketing/site-shell";
import { getMarketingMessages } from "@/i18n/marketing";
import { routes } from "@/lib/routes";
import { buildPageMetadata } from "@/lib/seo";

const t = getMarketingMessages("en");

export const metadata: Metadata = buildPageMetadata({
  title: t.meta.deleteTitle,
  description: t.meta.deleteDescription,
  path: "/delete-account",
});

export default function DeleteAccountPage() {
  return (
    <div className="min-h-dvh bg-bg text-ink">
      <MarketingHeader />
      <main id="main-content" className="mx-auto max-w-3xl px-4 py-12 sm:px-6">
        <h1 className="font-heading text-4xl font-extrabold text-ink">{t.deleteAccount.title}</h1>
        <p className="mt-3 text-base text-ink-2">{t.deleteAccount.lead}</p>

        <ol className="card-surface mt-8 space-y-4 p-6 text-sm text-ink-2">
          {t.deleteAccount.steps.map((step, idx) => (
            <li key={step} className="flex gap-3">
              <span className="inline-flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-accent-soft text-xs font-bold text-accent">
                {idx + 1}
              </span>
              <span>{step}</span>
            </li>
          ))}
        </ol>

        <section className="mt-8 space-y-3 text-sm leading-relaxed text-ink-2">
          <h2 className="font-heading text-xl font-bold text-ink">What gets deleted</h2>
          <p>{t.deleteAccount.whatGetsDeleted}</p>
          <p>{t.deleteAccount.graceNote}</p>
          <p>{t.deleteAccount.emailFallback}</p>
        </section>

        <div className="mt-8">
          <Link
            href={routes.contact}
            className="inline-flex min-h-[44px] items-center rounded-xl border border-ink bg-surface px-5 text-sm font-semibold text-ink hover:bg-bg focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
          >
            Go to Contact page
          </Link>
        </div>
      </main>
      <MarketingFooter />
    </div>
  );
}
