import type { Metadata } from "next";
import { HeroCtaButton } from "@/components/marketing/cta-link";
import { PricingCards } from "@/components/marketing/pricing-cards";
import { MarketingFooter, MarketingHeader } from "@/components/marketing/site-shell";
import { WaitlistForm } from "@/components/marketing/waitlist-form";
import { getMarketingMessages } from "@/i18n/marketing";
import { fetchPublicPlansServer } from "@/lib/api-client";
import { env } from "@/lib/env";
import { buildPageMetadata } from "@/lib/seo";

const t = getMarketingMessages("en");

export const metadata: Metadata = buildPageMetadata({
  title: t.meta.homeTitle,
  description: t.meta.homeDescription,
  path: "/",
});

export default async function LandingPage() {
  const plansData = await fetchPublicPlansServer();
  const playStoreUrl = (env.NEXT_PUBLIC_PLAY_STORE_URL ?? "").trim();
  const siteUrl = env.NEXT_PUBLIC_SITE_URL.replace(/\/$/, "");

  const softwareJsonLd = {
    "@context": "https://schema.org",
    "@type": "SoftwareApplication",
    name: "ReelVani",
    applicationCategory: "MultimediaApplication",
    operatingSystem: "Android, Web",
    description: t.meta.homeDescription,
    url: siteUrl,
    publisher: {
      "@type": "Organization",
      name: t.brand.maker,
    },
    offers: {
      "@type": "Offer",
      price: "0",
      priceCurrency: "INR",
    },
  };

  const faqJsonLd = {
    "@context": "https://schema.org",
    "@type": "FAQPage",
    mainEntity: t.faq.items.map((item) => ({
      "@type": "Question",
      name: item.question,
      acceptedAnswer: {
        "@type": "Answer",
        text: item.answer,
      },
    })),
  };

  return (
    <div className="min-h-dvh bg-bg text-ink">
      <MarketingHeader />

      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(softwareJsonLd) }}
      />
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(faqJsonLd) }}
      />

      <main id="main-content">
        {/* 1. Hero: one promise and ONE primary orange CTA */}
        <section className="mx-auto max-w-6xl px-4 pb-16 pt-12 sm:px-6 sm:pt-20">
          <div className="grid items-center gap-10 lg:grid-cols-12">
            <div className="lg:col-span-7">
              <p className="inline-block rounded-full bg-surface px-3.5 py-1 text-xs font-bold uppercase tracking-wide text-accent shadow-sm">
                {t.hero.eyebrow}
              </p>
              <h1 className="mt-4 font-heading text-4xl font-extrabold leading-tight tracking-tight text-ink sm:text-5xl">
                {t.hero.headline}
              </h1>
              <p className="mt-4 max-w-2xl text-lg leading-relaxed text-ink-2">
                {t.hero.subheadline}
              </p>
              <div className="mt-7 flex flex-wrap items-center gap-4">
                {playStoreUrl ? (
                  <a
                    href={playStoreUrl}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex min-h-[48px] items-center justify-center rounded-xl bg-brand px-7 text-base font-bold text-surface shadow-sm transition hover:bg-brand-hover focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ink"
                  >
                    {t.hero.playStoreBadge}
                  </a>
                ) : (
                  <HeroCtaButton href="#waitlist" label={t.hero.primaryCta} />
                )}
              </div>
              <p className="mt-4 text-sm text-ink-3">{t.brand.reassurance}</p>
            </div>

            {/* Obsidian 9:16 video stage only around the preview frame */}
            <div className="flex justify-center lg:col-span-5">
              <div className="w-full max-w-[270px] rounded-[28px] bg-stage p-3 shadow-xl">
                <div className="relative flex aspect-[9/16] flex-col justify-between rounded-[20px] border border-white/15 bg-gradient-to-b from-slate-800 to-slate-950 p-4 text-surface">
                  <div className="flex items-center justify-between gap-2">
                    <span className="rounded-full bg-white/15 px-2.5 py-1 text-[11px] font-semibold">
                      {t.hero.stageBadge}
                    </span>
                    <span className="rounded-full bg-ok/90 px-2 py-0.5 text-[11px] font-bold text-surface">
                      9:16
                    </span>
                  </div>
                  <div className="space-y-3 text-center">
                    <p className="rounded-lg bg-white/10 px-2.5 py-1.5 text-xs font-semibold text-surface">
                      {t.hero.stageLabel}
                    </p>
                    <p className="font-heading text-base font-bold text-gold">
                      Regional captions ready
                    </p>
                    <p className="text-[11px] text-white/75">{t.hero.stageNote}</p>
                  </div>
                  <div className="rounded-xl bg-white/10 p-2.5 text-center text-[11px] font-medium text-white/90">
                    Policy Shield: clear, warn, or block
                  </div>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* 2. The Problem */}
        <section className="mx-auto max-w-6xl px-4 py-14 sm:px-6">
          <div className="max-w-2xl">
            <h2 className="font-heading text-3xl font-extrabold text-ink">{t.problem.title}</h2>
            <p className="mt-2 text-base text-ink-2">{t.problem.lead}</p>
          </div>
          <div className="mt-8 grid gap-6 md:grid-cols-3">
            {t.problem.points.map((pt) => (
              <div key={pt.title} className="card-surface p-6">
                <h3 className="font-heading text-lg font-bold text-ink">{pt.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-ink-2">{pt.body}</p>
              </div>
            ))}
          </div>
        </section>

        {/* 3. How It Works in 3 Steps */}
        <section className="mx-auto max-w-6xl px-4 py-14 sm:px-6">
          <div className="max-w-2xl">
            <h2 className="font-heading text-3xl font-extrabold text-ink">{t.howItWorks.title}</h2>
            <p className="mt-2 text-base text-ink-2">{t.howItWorks.lead}</p>
          </div>
          <ol className="mt-8 grid gap-6 md:grid-cols-3">
            {t.howItWorks.steps.map((s) => (
              <li key={s.step} className="card-surface p-6">
                <span className="inline-flex h-9 w-9 items-center justify-center rounded-xl bg-accent-soft font-heading text-sm font-extrabold text-accent">
                  {s.step}
                </span>
                <h3 className="mt-4 font-heading text-lg font-bold text-ink">{s.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-ink-2">{s.body}</p>
              </li>
            ))}
          </ol>
        </section>

        {/* 4. The 7 Edit Tools */}
        <section className="mx-auto max-w-6xl px-4 py-14 sm:px-6">
          <div className="max-w-2xl">
            <h2 className="font-heading text-3xl font-extrabold text-ink">{t.tools.title}</h2>
            <p className="mt-2 text-base text-ink-2">{t.tools.lead}</p>
          </div>
          <div className="mt-8 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {t.tools.items.map((tool) => (
              <article key={tool.name} className="card-surface p-5">
                <span className="inline-block rounded-full bg-bg px-2.5 py-0.5 text-xs font-bold text-ink-2">
                  {tool.tag}
                </span>
                <h3 className="mt-3 font-heading text-base font-bold text-ink">{tool.name}</h3>
                <p className="mt-1.5 text-sm leading-relaxed text-ink-2">{tool.summary}</p>
              </article>
            ))}
          </div>
        </section>

        {/* 5. Personalization (Tailored for your business) */}
        <section className="mx-auto max-w-6xl px-4 py-14 sm:px-6">
          <div className="card-surface grid gap-8 p-6 sm:p-10 lg:grid-cols-2 lg:items-center">
            <div>
              <p className="text-xs font-bold uppercase tracking-wide text-ok">
                {t.personalization.badge}
              </p>
              <h2 className="mt-2 font-heading text-3xl font-extrabold text-ink">
                {t.personalization.title}
              </h2>
              <p className="mt-3 text-base leading-relaxed text-ink-2">
                {t.personalization.body}
              </p>
              <div className="mt-5 flex flex-wrap gap-2">
                {t.personalization.chips.map((chip) => (
                  <span
                    key={chip}
                    className="rounded-full bg-ok-soft px-3 py-1 text-xs font-bold text-ok"
                  >
                    {chip}
                  </span>
                ))}
              </div>
            </div>
            <div className="rounded-2xl border border-line bg-bg p-6">
              <p className="inline-block rounded-lg bg-surface px-3 py-1.5 text-xs font-bold text-ink shadow-sm">
                {t.personalization.previewLabel}
              </p>
              <p className="mt-4 text-sm text-ink-2">{t.personalization.previewNote}</p>
            </div>
          </div>
        </section>

        {/* 6. Policy Shield */}
        <section className="mx-auto max-w-6xl px-4 py-14 sm:px-6">
          <div className="max-w-2xl">
            <p className="text-xs font-bold uppercase tracking-wide text-accent">
              {t.policyShield.badge}
            </p>
            <h2 className="mt-2 font-heading text-3xl font-extrabold text-ink">
              {t.policyShield.title}
            </h2>
            <p className="mt-2 text-base text-ink-2">{t.policyShield.body}</p>
          </div>
          <div className="mt-8 grid gap-6 sm:grid-cols-2">
            {t.policyShield.checks.map((c) => (
              <div key={c.title} className="card-surface p-6">
                <h3 className="font-heading text-lg font-bold text-ink">{c.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-ink-2">{c.body}</p>
              </div>
            ))}
          </div>
        </section>

        {/* 7. Pricing (read from GET /v1/plans) */}
        <section id="pricing" className="mx-auto max-w-5xl px-4 py-14 sm:px-6">
          <div className="mx-auto mb-8 max-w-2xl text-center">
            <h2 className="font-heading text-3xl font-extrabold text-ink">{t.pricing.title}</h2>
            <p className="mt-2 text-base text-ink-2">{t.pricing.lead}</p>
          </div>
          <PricingCards plansData={plansData} ctaHref="#waitlist" playStoreUrl={playStoreUrl} />
        </section>

        {/* 8. FAQ */}
        <section className="mx-auto max-w-4xl px-4 py-14 sm:px-6">
          <h2 className="text-center font-heading text-3xl font-extrabold text-ink">
            {t.faq.title}
          </h2>
          <div className="mt-8 space-y-4">
            {t.faq.items.map((item) => (
              <details key={item.question} className="card-surface group p-5">
                <summary className="cursor-pointer list-none font-heading text-base font-bold text-ink focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand">
                  {item.question}
                </summary>
                <p className="mt-3 text-sm leading-relaxed text-ink-2">{item.answer}</p>
              </details>
            ))}
          </div>
        </section>

        {/* 9. Final CTA: Join the waitlist */}
        <section id="waitlist" className="mx-auto max-w-4xl px-4 py-16 text-center sm:px-6">
          <h2 className="font-heading text-3xl font-extrabold text-ink">{t.waitlist.title}</h2>
          <p className="mx-auto mt-2 max-w-xl text-base text-ink-2">{t.waitlist.lead}</p>
          <div className="mt-8">
            <WaitlistForm sourcePath="/" />
          </div>
          <p className="mt-5 text-sm text-ink-3">{t.brand.reassurance}</p>
        </section>
      </main>

      <MarketingFooter />
    </div>
  );
}
