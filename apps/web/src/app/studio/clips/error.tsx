"use client";

import Link from "next/link";
import { getMessages } from "@/i18n";
import { routes } from "@/lib/routes";
import { Button, Container } from "@/components/ui";

export default function BusinessError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  const t = getMessages("en");

  return (
    <main className="flex min-h-dvh items-center bg-bg py-10">
      <Container size="narrow">
        <section className="card-surface p-6 sm:p-8 text-center">
          <h1 className="font-heading text-2xl font-bold text-ink">
            {t.states.errorTitle}
          </h1>
          <p className="mt-2 text-base text-ink-2">{t.states.errorBody}</p>
          {error.digest ? (
            <p className="mt-3 text-xs text-ink-3">
              {t.states.requestIdLabel}: {error.digest}
            </p>
          ) : null}
          <div className="mt-6 flex flex-col gap-3 sm:flex-row sm:justify-center">
            <Button variant="primary" onClick={reset}>
              {t.common.retry}
            </Button>
            <Link
              href={routes.home}
              className="inline-flex min-h-[44px] items-center justify-center rounded-2xl border border-line bg-surface px-4 py-2.5 text-base font-semibold text-ink hover:bg-bg"
            >
              {t.common.goHome}
            </Link>
          </div>
        </section>
      </Container>
    </main>
  );
}
