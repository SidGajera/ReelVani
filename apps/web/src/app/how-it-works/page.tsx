import type { Metadata } from "next";
import { MarketingFooter, MarketingHeader } from "@/components/marketing/site-shell";
import { WaitlistForm } from "@/components/marketing/waitlist-form";
import { getMarketingMessages } from "@/i18n/marketing";
import { buildPageMetadata } from "@/lib/seo";

const t = getMarketingMessages("en");

export const metadata: Metadata = buildPageMetadata({
  title: t.meta.howTitle,
  description: t.meta.howDescription,
  path: "/how-it-works",
});

export default function HowItWorksPage() {
  return (
    <div className="min-h-dvh bg-bg text-ink">
      <MarketingHeader />
      <main id="main-content" className="mx-auto max-w-5xl px-4 py-12 sm:px-6 sm:py-16">
        <h1 className="font-heading text-4xl font-extrabold text-ink">{t.howItWorks.title}</h1>
        <p className="mt-3 max-w-2xl text-base text-ink-2">{t.howItWorks.lead}</p>

        <ol className="mt-8 grid gap-6 md:grid-cols-3">
          {t.howItWorks.steps.map((s) => (
            <li key={s.step} className="card-surface p-6">
              <span className="inline-flex h-9 w-9 items-center justify-center rounded-xl bg-accent-soft font-heading text-sm font-extrabold text-accent">
                {s.step}
              </span>
              <h2 className="mt-4 font-heading text-lg font-bold text-ink">{s.title}</h2>
              <p className="mt-2 text-sm leading-relaxed text-ink-2">{s.body}</p>
            </li>
          ))}
        </ol>

        <section className="mt-14">
          <h2 className="font-heading text-3xl font-extrabold text-ink">{t.tools.title}</h2>
          <p className="mt-2 text-base text-ink-2">{t.tools.lead}</p>
          <div className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {t.tools.items.map((tool) => (
              <article key={tool.name} className="card-surface p-5">
                <span className="inline-block rounded-full bg-bg px-2.5 py-0.5 text-xs font-bold text-ink-2">
                  {tool.tag}
                </span>
                <h3 className="mt-3 font-heading text-base font-bold text-ink">{tool.name}</h3>
                <p className="mt-1.5 text-sm text-ink-2">{tool.summary}</p>
              </article>
            ))}
          </div>
        </section>

        <section className="mt-16 text-center">
          <h2 className="font-heading text-2xl font-extrabold text-ink">{t.waitlist.title}</h2>
          <div className="mt-6">
            <WaitlistForm sourcePath="/how-it-works" />
          </div>
        </section>
      </main>
      <MarketingFooter />
    </div>
  );
}
