"use client";

import { useEffect, useRef, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { routes } from "@/lib/routes";
import { Badge, Button, Container } from "@/components/ui";
import { ArrowRightIcon, BrandMarkIcon } from "@/components/ui/icons";
import { INTRO_SLIDES } from "./constants";

export function IntroSlider() {
  const router = useRouter();
  const [index, setIndex] = useState(0);
  const startX = useRef<number | null>(null);
  const isLast = index === INTRO_SLIDES.length - 1;
  const slide = INTRO_SLIDES[index] ?? INTRO_SLIDES[0];

  useEffect(() => {
    // Prefetch sign-in route and next slide media slot ahead of navigation.
    if (index >= INTRO_SLIDES.length - 2) {
      router.prefetch(routes.signIn);
    }
  }, [index, router]);

  function handlePointerDown(e: React.PointerEvent<HTMLDivElement>) {
    startX.current = e.clientX;
  }

  function handlePointerUp(e: React.PointerEvent<HTMLDivElement>) {
    if (startX.current === null) return;
    const delta = e.clientX - startX.current;
    startX.current = null;
    if (delta < -48 && index < INTRO_SLIDES.length - 1) {
      setIndex((v) => v + 1);
    } else if (delta > 48 && index > 0) {
      setIndex((v) => v - 1);
    }
  }

  function handleNext() {
    if (isLast) {
      router.push(routes.signIn);
      return;
    }
    setIndex((v) => v + 1);
  }

  return (
    <main className="min-h-dvh bg-bg py-6 md:py-12">
      <Container size="default">
        <header className="flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <BrandMarkIcon className="h-8 w-8" />
            <span className="font-heading text-lg font-extrabold text-ink">Reelvani</span>
          </div>
          <Link
            href={routes.signIn}
            className="inline-flex min-h-[44px] items-center rounded-xl px-3 text-sm font-semibold text-ink-2 hover:text-ink"
          >
            Skip
          </Link>
        </header>

        <div className="mt-6 grid gap-6 md:mt-10 md:grid-cols-12 md:items-center">
          <div
            onPointerDown={handlePointerDown}
            onPointerUp={handlePointerUp}
            className="card-surface select-none p-6 md:col-span-7 md:p-10"
            role="region"
            aria-label={`Slide ${index + 1} of ${INTRO_SLIDES.length}`}
          >
            <div className="flex items-center justify-between gap-3">
              <span className="text-xs font-semibold uppercase tracking-wide text-ink-3">
                {slide.eyebrow}
              </span>
              <Badge tone="accent">{slide.badge}</Badge>
            </div>
            <h1 className="mt-5 font-heading text-3xl font-extrabold leading-tight text-ink md:text-4xl">
              {slide.title}
            </h1>
            <p className="mt-4 text-base leading-relaxed text-ink-2 md:text-lg">{slide.body}</p>

            <div className="mt-8 flex items-center gap-2" aria-label="Slide progress">
              {INTRO_SLIDES.map((s, i) => (
                <button
                  key={s.title}
                  type="button"
                  onClick={() => setIndex(i)}
                  aria-label={`Go to slide ${i + 1}`}
                  className="inline-flex h-[44px] items-center px-0.5"
                >
                  <span
                    className={
                      i === index
                        ? "block h-2.5 w-8 rounded-full bg-brand transition-all"
                        : "block h-2.5 w-2.5 rounded-full bg-border-strong transition-all"
                    }
                  />
                </button>
              ))}
            </div>

            <div className="mt-4 flex flex-col gap-3 sm:flex-row sm:items-center">
              <Button
                variant="primary"
                size="lg"
                onClick={handleNext}
                className="w-full sm:w-auto"
              >
                <span>{isLast ? "Create your studio" : "Next"}</span>
                <ArrowRightIcon className="h-5 w-5" />
              </Button>
              {index > 0 ? (
                <Button
                  variant="ghost"
                  size="lg"
                  onClick={() => setIndex((v) => v - 1)}
                  className="w-full sm:w-auto"
                >
                  Back
                </Button>
              ) : null}
            </div>
          </div>

          <aside className="hidden md:col-span-5 md:block">
            <div className="rounded-3xl bg-stage p-5 shadow-md">
              <div className="flex aspect-[9/16] max-h-[420px] w-full flex-col justify-between rounded-2xl bg-surface/10 p-5 text-white">
                <span className="inline-flex w-fit rounded-full bg-accent/90 px-3 py-1 text-xs font-semibold">
                  Preview frame
                </span>
                <div>
                  <p className="font-heading text-xl font-extrabold leading-snug">
                    {slide.title}
                  </p>
                  <p className="mt-2 text-xs text-white/80">
                    Nothing posts without your approval. Easy undo anytime.
                  </p>
                </div>
              </div>
            </div>
          </aside>
        </div>
      </Container>
    </main>
  );
}
