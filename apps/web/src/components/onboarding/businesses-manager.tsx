"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import {
  ApiError,
  archiveBusiness,
  fetchMyProfile,
  getActiveBusinessId,
  listBusinesses,
  setActiveBusinessId,
  type BusinessResponse,
  type ProfileResponse,
} from "@/lib/api-client";
import { routes } from "@/lib/routes";
import { Badge, Button, Container, Skeleton } from "@/components/ui";
import { BrandMarkIcon } from "@/components/ui/icons";
import { BusinessSwitcher } from "./business-switcher";

export function BusinessesManager() {
  const router = useRouter();
  const [profile, setProfile] = useState<ProfileResponse | null>(null);
  const [businesses, setBusinesses] = useState<BusinessResponse[]>([]);
  const [activeId, setActiveId] = useState<string>("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    let alive = true;
    async function load() {
      setLoading(true);
      setError("");
      try {
        const [p, list] = await Promise.all([fetchMyProfile(), listBusinesses()]);
        if (!alive) return;
        setProfile(p);
        const items = list.items ?? [];
        setBusinesses(items);
        const stored = getActiveBusinessId();
        const valid = items.find((b) => b.id === stored)?.id ?? items[0]?.id ?? "";
        if (valid) setActiveBusinessId(valid);
        setActiveId(valid);
      } catch (err) {
        if (!alive) return;
        setError(
          err instanceof ApiError
            ? err.user.message
            : "Sign in to view Your businesses.",
        );
      } finally {
        if (alive) setLoading(false);
      }
    }
    void load();
    return () => {
      alive = false;
    };
  }, []);

  async function handleArchive(bizId: string) {
    setError("");
    try {
      await archiveBusiness(bizId);
      setBusinesses((prev) => prev.filter((b) => b.id !== bizId));
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Could not archive business.");
    }
  }

  const greetingName = profile?.first_name?.trim() || "there";

  return (
    <main className="min-h-dvh bg-bg py-6 md:py-12">
      <Container size="default">
        <header className="flex flex-wrap items-center justify-between gap-3">
          <Link href={routes.home} className="flex items-center gap-2.5">
            <BrandMarkIcon className="h-8 w-8" />
            <span className="font-heading text-lg font-extrabold text-ink">Your Studio</span>
          </Link>
          <BusinessSwitcher
            businesses={businesses}
            activeBusinessId={activeId}
            onChange={setActiveId}
          />
        </header>

        <section className="mt-8 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-accent">Hello, {greetingName}</p>
            <h1 className="mt-1 font-heading text-3xl font-extrabold text-ink">Your businesses</h1>
            <p className="mt-1 text-sm text-ink-2">
              Each business keeps its own brand memory, projects, assets, and quota counts.
            </p>
          </div>
          <Button
            variant="primary"
            size="md"
            onClick={() => router.push(routes.onboarding.business)}
          >
            Add business
          </Button>
        </section>

        {error ? (
          <p className="mt-6 rounded-2xl border border-border bg-surface p-4 text-sm text-ink-2">
            {error}{" "}
            <Link href={routes.signIn} className="font-semibold text-accent underline">
              Sign in
            </Link>
          </p>
        ) : null}

        {loading ? (
          <div className="mt-6 grid gap-4 md:grid-cols-2">
            <Skeleton className="h-36 rounded-2xl" />
            <Skeleton className="h-36 rounded-2xl" />
          </div>
        ) : businesses.length === 0 ? (
          <div className="card-surface mt-6 p-8 text-center">
            <p className="font-heading text-xl font-bold text-ink">No businesses yet</p>
            <p className="mt-2 text-sm text-ink-2">
              Create your first business to unlock Your Studio and default brand memory.
            </p>
          </div>
        ) : (
          <div className="mt-6 grid gap-4 md:grid-cols-2">
            {businesses.map((biz) => {
              const isActive = biz.id === activeId;
              return (
                <article key={biz.id} className="card-surface flex flex-col justify-between p-5">
                  <div>
                    <div className="flex items-start justify-between gap-2">
                      <h2 className="font-heading text-xl font-bold text-ink">{biz.name}</h2>
                      <Badge tone={isActive ? "accent" : "neutral"}>
                        {isActive ? "Active" : biz.role}
                      </Badge>
                    </div>
                    <p className="mt-1 text-sm text-ink-2">
                      {[biz.category, biz.city].filter(Boolean).join(" / ") || "Setup in progress"}
                    </p>
                    {biz.description ? (
                      <p className="mt-3 line-clamp-2 text-sm text-ink-2">{biz.description}</p>
                    ) : null}
                  </div>

                  <div className="mt-5 flex flex-wrap items-center gap-2">
                    <Button
                      variant="secondary"
                      size="md"
                      onClick={() => {
                        setActiveBusinessId(biz.id);
                        setActiveId(biz.id);
                      }}
                    >
                      {isActive ? "Selected" : "Switch to this"}
                    </Button>
                    <Link
                      href={routes.onboarding.logo}
                      onClick={() => setActiveBusinessId(biz.id)}
                      className="inline-flex min-h-[44px] items-center rounded-xl px-3 text-sm font-semibold text-ink-2 hover:text-ink"
                    >
                      Logo & tint
                    </Link>
                    <button
                      type="button"
                      onClick={() => void handleArchive(biz.id)}
                      className="inline-flex min-h-[44px] items-center rounded-xl px-3 text-sm font-semibold text-ink-3 hover:text-ink"
                    >
                      Archive
                    </button>
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </Container>
    </main>
  );
}
