import Link from "next/link";
import { getMarketingMessages } from "@/i18n/marketing";
import { routes } from "@/lib/routes";

export function MarketingHeader() {
  const t = getMarketingMessages("en");
  return (
    <header className="border-b border-line bg-surface">
      <a
        href="#main-content"
        className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-50 focus:rounded-xl focus:bg-ink focus:px-4 focus:py-2 focus:text-sm focus:font-semibold focus:text-surface"
      >
        {t.nav.skipToContent}
      </a>
      <div className="mx-auto flex max-w-6xl items-center justify-between gap-4 px-4 py-3 sm:px-6">
        <Link
          href={routes.home}
          className="inline-flex min-h-[44px] items-center gap-2 rounded-xl font-heading text-lg font-extrabold text-ink focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
        >
          <span
            aria-hidden="true"
            className="inline-flex h-8 w-8 items-center justify-center rounded-lg bg-brand text-sm font-extrabold text-surface"
          >
            R
          </span>
          <span>{t.brand.name}</span>
        </Link>
        <nav aria-label="Primary" className="flex items-center gap-1 sm:gap-2">
          <Link
            href={routes.howItWorks}
            className="inline-flex min-h-[44px] items-center rounded-xl px-3 text-sm font-semibold text-ink-2 hover:bg-bg hover:text-ink focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
          >
            {t.nav.howItWorks}
          </Link>
          <Link
            href={routes.pricing}
            className="inline-flex min-h-[44px] items-center rounded-xl px-3 text-sm font-semibold text-ink-2 hover:bg-bg hover:text-ink focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
          >
            {t.nav.pricing}
          </Link>
          <Link
            href={routes.contact}
            className="hidden min-h-[44px] items-center rounded-xl px-3 text-sm font-semibold text-ink-2 hover:bg-bg hover:text-ink focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand sm:inline-flex"
          >
            {t.nav.contact}
          </Link>
        </nav>
      </div>
    </header>
  );
}

export function MarketingFooter() {
  const t = getMarketingMessages("en");
  const links = [
    { href: routes.howItWorks, label: t.nav.howItWorks },
    { href: routes.pricing, label: t.nav.pricing },
    { href: routes.privacy, label: t.footer.privacy },
    { href: routes.terms, label: t.footer.terms },
    { href: routes.refundPolicy, label: t.footer.refundPolicy },
    { href: routes.contact, label: t.footer.contact },
    { href: routes.deleteAccount, label: t.footer.deleteAccount },
  ];
  return (
    <footer className="mt-16 border-t border-line bg-surface">
      <div className="mx-auto max-w-6xl px-4 py-10 sm:px-6">
        <div className="flex flex-col gap-6 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="font-heading text-base font-extrabold text-ink">{t.brand.name}</p>
            <p className="mt-1 text-sm text-ink-2">{t.brand.reassurance}</p>
          </div>
          <nav aria-label="Footer" className="flex flex-wrap gap-x-4 gap-y-1">
            {links.map((item) => (
              <Link
                key={item.href}
                href={item.href}
                className="inline-flex min-h-[44px] items-center text-sm font-medium text-ink-2 underline-offset-4 hover:text-ink hover:underline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
              >
                {item.label}
              </Link>
            ))}
          </nav>
        </div>
        <p className="mt-6 text-xs text-ink-3">{t.footer.copyright}</p>
      </div>
    </footer>
  );
}

export function LegalDraftBanner() {
  const t = getMarketingMessages("en");
  return (
    <div
      role="note"
      className="mb-6 rounded-2xl border border-amber-500/40 bg-amber-50 p-4 text-sm font-semibold text-amber-950"
    >
      {t.legal.draftBanner}
    </div>
  );
}
