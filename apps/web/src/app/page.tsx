import Link from "next/link";
import { getMessages } from "@/i18n";
import { routes } from "@/lib/routes";
import { Badge, Container } from "@/components/ui";
import { ArrowRightIcon, BrandMarkIcon } from "@/components/ui/icons";

export default function HomePage() {
  const t = getMessages("en");

  return (
    <main className="min-h-dvh bg-bg py-8 sm:py-14">
      <Container size="default">
        <header className="flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <BrandMarkIcon className="h-8 w-8" />
            <span className="font-heading text-xl font-extrabold tracking-tight text-ink">
              {t.meta.appName}
            </span>
          </div>
          <Badge tone="accent">{t.home.badge}</Badge>
        </header>

        <section className="card-surface mt-10 p-6 sm:p-10">
          <div className="max-w-xl">
            <h1 className="font-heading text-3xl font-extrabold leading-tight tracking-tight text-ink sm:text-4xl">
              {t.home.heading}
            </h1>
            <p className="mt-4 text-base text-ink-2 sm:text-lg">{t.home.subheading}</p>
            <div className="mt-8 flex flex-col gap-3 sm:flex-row sm:items-center">
              <Link
                href={routes.onboarding.business}
                className="inline-flex min-h-[52px] items-center justify-center gap-2 rounded-2xl bg-brand px-6 py-3.5 font-heading text-base font-bold text-ink shadow-[0_6px_18px_rgba(249,115,22,0.22)] hover:bg-brand-hover"
              >
                <span>{t.home.ctaStart}</span>
                <ArrowRightIcon className="h-5 w-5" />
              </Link>
              <Link
                href={routes.intro}
                className="inline-flex min-h-[48px] items-center justify-center rounded-2xl border border-line bg-surface px-5 py-3 text-sm font-semibold text-ink hover:bg-bg"
              >
                Intro tour
              </Link>
              <Link
                href={routes.signIn}
                className="inline-flex min-h-[48px] items-center justify-center rounded-2xl px-4 py-3 text-sm font-semibold text-ink-2 hover:text-ink"
              >
                Sign in
              </Link>
            </div>
            <p className="mt-6 text-sm text-ink-3">{t.home.note}</p>
          </div>
        </section>
      </Container>
    </main>
  );
}
