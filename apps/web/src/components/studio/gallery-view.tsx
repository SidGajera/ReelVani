"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import {
  ApiError,
  deleteAsset,
  getActiveBusinessId,
  getAssetSignedUrl,
  listAssets,
  type AssetListItem,
} from "@/lib/api-client";
import { routes } from "@/lib/routes";
import { Badge, Container, Skeleton } from "@/components/ui";
import { BrandMarkIcon } from "@/components/ui/icons";

const FOLDERS = [
  { key: "", label: "All" },
  { key: "source_video", label: "Videos" },
  { key: "source_image", label: "Images" },
  { key: "logo", label: "Logos" },
  { key: "export", label: "Exports" },
] as const;

export function GalleryView() {
  const [folder, setFolder] = useState<string>("");
  const [items, setItems] = useState<AssetListItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    let alive = true;
    async function load() {
      const businessId = getActiveBusinessId();
      if (!businessId) {
        if (!alive) return;
        setLoading(false);
        setError("Select a business first under Your businesses.");
        return;
      }
      setLoading(true);
      setError("");
      try {
        const res = await listAssets(businessId, folder || undefined);
        if (!alive) return;
        setItems(res.items ?? []);
      } catch (err) {
        if (!alive) return;
        setError(err instanceof ApiError ? err.user.message : "Could not load gallery.");
      } finally {
        if (alive) setLoading(false);
      }
    }
    void load();
    return () => {
      alive = false;
    };
  }, [folder]);

  async function handleOpen(assetId: string) {
    const businessId = getActiveBusinessId();
    if (!businessId) return;
    try {
      const signed = await getAssetSignedUrl(businessId, assetId);
      window.open(signed.url, "_blank", "noopener,noreferrer");
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Could not open file.");
    }
  }

  async function handleDelete(assetId: string) {
    const businessId = getActiveBusinessId();
    if (!businessId) return;
    try {
      await deleteAsset(businessId, assetId);
      setItems((prev) => prev.filter((item) => item.id !== assetId));
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Could not delete file.");
    }
  }

  return (
    <main className="min-h-dvh bg-bg py-6 md:py-10">
      <Container size="default">
        <header className="flex flex-wrap items-center justify-between gap-3">
          <Link href={routes.businesses} className="flex items-center gap-2.5">
            <BrandMarkIcon className="h-8 w-8" />
            <span className="font-heading text-lg font-extrabold text-ink">Your Studio</span>
          </Link>
          <Link
            href={routes.upload}
            className="inline-flex min-h-[44px] items-center rounded-2xl bg-brand px-5 text-sm font-bold text-ink shadow-[0_6px_18px_rgba(249,115,22,0.22)] hover:bg-brand-hover"
          >
            Upload clip
          </Link>
        </header>

        <section className="mt-6">
          <h1 className="font-heading text-3xl font-extrabold text-ink">Gallery and folders</h1>
          <p className="mt-1 text-sm text-ink-2">
            Uses 320 px thumbnails only with lazy loading. Signed links expire in 15 minutes.
          </p>

          <div className="mt-4 flex flex-wrap gap-2" role="tablist" aria-label="Asset folders">
            {FOLDERS.map((f) => {
              const active = folder === f.key;
              return (
                <button
                  key={f.label}
                  type="button"
                  role="tab"
                  aria-selected={active}
                  onClick={() => setFolder(f.key)}
                  className={
                    active
                      ? "inline-flex min-h-[44px] items-center rounded-full border border-accent bg-accent-soft px-4 text-sm font-semibold text-ink"
                      : "inline-flex min-h-[44px] items-center rounded-full border border-line bg-surface px-4 text-sm font-semibold text-ink-2 hover:text-ink"
                  }
                >
                  {f.label}
                </button>
              );
            })}
          </div>
        </section>

        {error ? (
          <p className="mt-6 rounded-2xl border border-border bg-surface p-4 text-sm text-ink-2">
            {error}
          </p>
        ) : null}

        {loading ? (
          <div className="mt-6 grid grid-cols-2 gap-4 md:grid-cols-4">
            <Skeleton className="aspect-[9/16] rounded-2xl" />
            <Skeleton className="aspect-[9/16] rounded-2xl" />
            <Skeleton className="aspect-[9/16] rounded-2xl" />
            <Skeleton className="aspect-[9/16] rounded-2xl" />
          </div>
        ) : items.length === 0 ? (
          <div className="card-surface mt-6 p-10 text-center">
            <p className="font-heading text-xl font-bold text-ink">No clips in this folder yet</p>
            <p className="mt-2 text-sm text-ink-2">
              Upload a video or record with the 9:16 guide to fill your gallery.
            </p>
          </div>
        ) : (
          <div className="mt-6 grid grid-cols-2 gap-4 md:grid-cols-4">
            {items.map((item) => (
              <article key={item.id} className="card-surface flex flex-col overflow-hidden">
                <div className="relative aspect-[9/16] w-full bg-stage">
                  {item.thumbnail_320_url ? (
                    // eslint-disable-next-line @next/next/no-img-element
                    <img
                      src={item.thumbnail_320_url}
                      alt={item.kind}
                      width={item.width ?? 320}
                      height={item.height ?? 568}
                      loading="lazy"
                      className="h-full w-full object-cover"
                      style={
                        item.blur_placeholder
                          ? { backgroundImage: `url(${item.blur_placeholder})`, backgroundSize: "cover" }
                          : undefined
                      }
                    />
                  ) : (
                    <div className="flex h-full items-center justify-center px-3 text-center text-xs text-white/70">
                      {item.status === "uploading" ? "Processing..." : item.kind}
                    </div>
                  )}
                </div>
                <div className="flex flex-1 flex-col justify-between p-3">
                  <div className="flex items-center justify-between gap-2">
                    <Badge tone={item.status === "ready" ? "ok" : "neutral"}>{item.status}</Badge>
                    <span className="text-[11px] text-ink-3">
                      {(item.bytes / (1024 * 1024)).toFixed(1)} MB
                    </span>
                  </div>
                  <div className="mt-3 flex items-center justify-between gap-2">
                    <button
                      type="button"
                      onClick={() => void handleOpen(item.id)}
                      className="inline-flex min-h-[44px] items-center text-xs font-semibold text-accent hover:underline"
                    >
                      Open
                    </button>
                    <button
                      type="button"
                      onClick={() => void handleDelete(item.id)}
                      className="inline-flex min-h-[44px] items-center text-xs font-semibold text-ink-3 hover:text-ink"
                    >
                      Delete
                    </button>
                  </div>
                </div>
              </article>
            ))}
          </div>
        )}
      </Container>
    </main>
  );
}
