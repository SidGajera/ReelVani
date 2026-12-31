"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import {
  ApiError,
  fetchBrandMemory,
  fetchProjects,
  getActiveBusinessId,
  type BrandMemoryItem,
  type ProjectListResponse,
} from "@/lib/api-client";
import { routes } from "@/lib/routes";
import { Badge, Button, Container } from "@/components/ui";

export function YourStudioView() {
  const [projects, setProjects] = useState<NonNullable<ProjectListResponse["items"]>>([]);
  const [memory, setMemory] = useState<BrandMemoryItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    let active = true;
    async function load() {
      const biz = getActiveBusinessId();
      if (!biz) {
        if (active) {
          setLoading(false);
          setError("Sign in and select a business to open Your Studio.");
        }
        return;
      }
      try {
        const [projRes, memRes] = await Promise.all([fetchProjects(biz), fetchBrandMemory(biz)]);
        if (!active) return;
        setProjects(projRes.items ?? []);
        setMemory(memRes.items ?? []);
      } catch (err) {
        if (active) setError(err instanceof ApiError ? err.message : "Could not load Your Studio.");
      } finally {
        if (active) setLoading(false);
      }
    }
    void load();
    return () => {
      active = false;
    };
  }, []);

  return (
    <main className="min-h-dvh bg-bg py-6 md:py-10">
      <Container size="default">
        <header className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wide text-ink-3">P1-23</p>
            <h1 className="font-heading text-2xl font-extrabold text-ink md:text-3xl">Your Studio</h1>
          </div>
          <Link href={routes.upload}>
            <Button variant="primary" size="md">
              New reel
            </Button>
          </Link>
        </header>

        <section className="card-surface mt-5 p-5" aria-label="Brand memory chips">
          <div className="flex items-center justify-between gap-2">
            <h2 className="font-heading text-base font-bold text-ink">Brand memory</h2>
            <Link href={routes.businesses} className="text-sm font-semibold text-accent hover:underline">
              Switch business
            </Link>
          </div>
          <div className="mt-3 flex flex-wrap gap-2">
            {memory.length > 0 ? (
              memory.map((item) => (
                <Badge key={item.key} tone={item.locked ? "accent" : "neutral"}>
                  {item.key}
                  {item.locked ? " (locked)" : ""}
                </Badge>
              ))
            ) : (
              <p className="text-sm text-ink-2">No brand memory chips saved yet.</p>
            )}
          </div>
        </section>

        <section className="mt-6" aria-label="Recent videos">
          <div className="flex items-center justify-between">
            <h2 className="font-heading text-lg font-bold text-ink">Recent videos</h2>
            <Link href={routes.gallery} className="text-sm font-semibold text-ink-2 hover:text-ink">
              View clips
            </Link>
          </div>

          {loading ? (
            <p className="mt-3 text-sm text-ink-2">Loading recent videos...</p>
          ) : error ? (
            <p className="mt-3 rounded-xl border border-danger/30 bg-surface p-3 text-sm text-danger" role="alert">
              {error}
            </p>
          ) : projects.length === 0 ? (
            <div className="card-surface mt-3 p-6 text-center">
              <p className="text-sm text-ink-2">No reels yet. Upload a clip to create your first reel.</p>
            </div>
          ) : (
            <div className="mt-3 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
              {projects.map((p) => (
                <article key={p.project_id} className="card-surface flex flex-col justify-between p-4">
                  <div>
                    <div className="flex items-center justify-between gap-2">
                      <h3 className="font-heading text-base font-bold text-ink">{p.title}</h3>
                      <Badge tone={p.status === "ready" ? "ok" : "neutral"}>{p.status}</Badge>
                    </div>
                    <p className="mt-1 text-xs text-ink-3">EDL v{p.edl_version}</p>
                  </div>
                  <div className="mt-4 flex gap-2">
                    <Link href={routes.editor(p.project_id)}>
                      <Button variant="secondary">Edit</Button>
                    </Link>
                    <Link href={routes.generate(p.project_id)}>
                      <Button variant="ghost">Generate</Button>
                    </Link>
                  </div>
                </article>
              ))}
            </div>
          )}
        </section>
      </Container>
    </main>
  );
}
