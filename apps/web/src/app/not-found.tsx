import Link from "next/link";
import { MarketingFooter, MarketingHeader } from "@/components/marketing/site-shell";
import { getMarketingMessages } from "@/i18n/marketing";
import { routes } from "@/lib/routes";

export default function NotFound() {
  const t = getMarketingMessages("en");
  return (
    <div className="min-h-dvh bg-bg text-ink">
      <MarketingHeader />
      <main id="main-content" className="mx-auto max-w-xl px-4 py-20 text-center sm:px-6">
        <p className="font-heading text-sm font-extrabold uppercase tracking-wide text-accent">
          404
        </p>
        <h1 className="mt-2 font-heading text-4xl font-extrabold text-ink">{t.notFound.title}</h1>
        <p className="mt-3 text-base text-ink-2">{t.notFound.body}</p>
        <div className="mt-8">
          <Link
            href={routes.home}
            className="inline-flex min-h-[44px] items-center justify-center rounded-xl bg-brand px-6 text-sm font-bold text-surface hover:bg-brand-hover focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ink"
          >
            {t.notFound.backHome}
          </Link>
        </div>
      </main>
      <MarketingFooter />
    </div>
  );
}
