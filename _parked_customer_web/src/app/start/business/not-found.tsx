import Link from "next/link";
import { getMessages } from "@/i18n";
import { routes } from "@/lib/routes";
import { Container } from "@/components/ui";

export default function BusinessNotFound() {
  const t = getMessages("en");

  return (
    <main className="flex min-h-dvh items-center bg-bg py-10">
      <Container size="narrow">
        <section className="card-surface p-6 sm:p-8 text-center">
          <p className="text-sm font-semibold text-accent">404</p>
          <h1 className="mt-2 font-heading text-2xl font-bold text-ink">
            {t.states.notFoundTitle}
          </h1>
          <p className="mt-2 text-base text-ink-2">{t.states.notFoundBody}</p>
          <div className="mt-6 flex justify-center">
            <Link
              href={routes.onboarding.business}
              className="inline-flex min-h-[48px] items-center justify-center rounded-2xl bg-brand px-6 py-3 font-heading text-base font-bold text-ink shadow-[0_6px_18px_rgba(249,115,22,0.22)] hover:bg-brand-hover"
            >
              {t.business.pageTitle}
            </Link>
          </div>
        </section>
      </Container>
    </main>
  );
}
