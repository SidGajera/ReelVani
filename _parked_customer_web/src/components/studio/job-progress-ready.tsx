"use client";

import { useCallback, useEffect, useState } from "react";
import Link from "next/link";
import {
  ApiError,
  cancelJob,
  createAssetShareLink,
  fetchJob,
  getActiveBusinessId,
  getAssetDownloadUrl,
  requestDownloadAllZip,
  retryFailedOutputs,
  streamJobEvents,
  type JobOutputItem,
  type JobResponse,
} from "@/lib/api-client";
import { routes } from "@/lib/routes";
import { Badge, Button, Container, Sheet } from "@/components/ui";

const REASSURANCE = "Nothing posts without your approval. Easy undo anytime.";

const STAGES = [
  { id: "policy", label: "Checked Policy Shield", minPct: 5 },
  { id: "edits", label: "Applied your edits", minPct: 20 },
  { id: "render", label: "Rendering", minPct: 45 },
  { id: "finalize", label: "Writing captions and cover", minPct: 85 },
];

const SHARE_CHANNELS = [
  { id: "whatsapp", label: "WhatsApp", href: (u: string) => `https://wa.me/?text=${encodeURIComponent(u)}` },
  { id: "instagram", label: "Instagram", href: null },
  { id: "facebook", label: "Facebook", href: (u: string) => `https://www.facebook.com/sharer/sharer.php?u=${encodeURIComponent(u)}` },
  { id: "youtube", label: "YouTube Shorts", href: null },
  { id: "linkedin", label: "LinkedIn", href: (u: string) => `https://www.linkedin.com/sharing/share-offsite/?url=${encodeURIComponent(u)}` },
  { id: "telegram", label: "Telegram", href: (u: string) => `https://t.me/share/url?url=${encodeURIComponent(u)}` },
];

function labelForOutput(out: JobOutputItem): string {
  const map: Record<string, string> = {
    reel_mp4: "Reel 9:16 (MP4)",
    square_mp4: "Square 1:1 (MP4)",
    cover_jpg: "Cover image (JPG)",
    captions_srt: "Captions (SRT)",
    audio_mp3: "Audio track (MP3)",
    lang_variant: `Language variant (${out.variant ?? "alt"})`,
    hook_variant: `Hook variant (${out.variant ?? "hook"})`,
  };
  return map[out.kind] ?? out.kind;
}

export function JobProgressReadyView({ jobId }: { jobId: string }) {
  const [businessId, setBusinessId] = useState("");
  const [job, setJob] = useState<JobResponse | null>(null);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const [cancelOpen, setCancelOpen] = useState(false);
  const [cancelling, setCancelling] = useState(false);
  const [retrying, setRetrying] = useState(false);
  const [zipLoading, setZipLoading] = useState(false);
  const [shareOpen, setShareOpen] = useState(false);
  const [shareUrl, setShareUrl] = useState("");
  const [previewUrl, setPreviewUrl] = useState("");
  const [activeShareAssetId, setActiveShareAssetId] = useState<string | null>(null);

  const loadJob = useCallback(
    async (biz: string) => {
      const data = await fetchJob(biz, jobId);
      setJob(data);
      const reelDone = data.outputs?.find((o) => o.kind === "reel_mp4" && o.state === "done" && o.asset_id);
      if (reelDone?.asset_id && !previewUrl) {
        try {
          const signed = await getAssetDownloadUrl(biz, reelDone.asset_id);
          setPreviewUrl(signed.url);
          setActiveShareAssetId(reelDone.asset_id);
        } catch {
          // Preview optional if signed URL temporarily fails.
        }
      }
      return data;
    },
    [jobId, previewUrl],
  );

  useEffect(() => {
    const ac = new AbortController();
    let pollTimer: number | null = null;

    const startPolling = (biz: string) => {
      if (pollTimer !== null || ac.signal.aborted) return;
      pollTimer = window.setInterval(() => {
        void loadJob(biz).then((latest) => {
          if (latest.state === "done" || latest.state === "failed" || latest.state === "cancelled" || latest.state === "partial") {
            if (pollTimer !== null) {
              window.clearInterval(pollTimer);
              pollTimer = null;
            }
          }
        }).catch(() => {
          // Keep polling on transient blips.
        });
      }, 2000);
    };

    async function boot() {
      const biz = getActiveBusinessId();
      if (!biz) {
        setError("Pick a business first to view this render job.");
        return;
      }
      setBusinessId(biz);
      try {
        const initial = await loadJob(biz);
        if (initial.state === "done" || initial.state === "failed" || initial.state === "cancelled" || initial.state === "partial") {
          return;
        }
        let sawTerminal = false;
        await streamJobEvents(biz, jobId, ac.signal, (ev) => {
          setJob((prev) =>
            prev
              ? {
                  ...prev,
                  state: (ev.state as JobResponse["state"]) ?? prev.state,
                  progress_pct: ev.progress_pct ?? prev.progress_pct,
                  stage: ev.stage ?? prev.stage,
                  error_code: ev.error_code ?? prev.error_code,
                }
              : prev,
          );
          if (ev.state === "done" || ev.state === "partial" || ev.state === "failed" || ev.state === "cancelled") {
            sawTerminal = true;
            void loadJob(biz);
          }
        });
        if (!sawTerminal && !ac.signal.aborted) {
          startPolling(biz);
        }
      } catch (err) {
        if (!ac.signal.aborted) {
          setError(err instanceof ApiError ? err.message : "Could not stream live updates; falling back to polling.");
          startPolling(biz);
        }
      }
    }

    void boot();

    return () => {
      ac.abort();
      if (pollTimer !== null) window.clearInterval(pollTimer);
    };
  }, [jobId, loadJob]);

  async function handleCancel() {
    if (!businessId) return;
    setCancelling(true);
    try {
      await cancelJob(businessId, jobId);
      setCancelOpen(false);
      await loadJob(businessId);
      setNotice("Stopped at your request. Any files already finished were kept.");
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Could not cancel job.");
    } finally {
      setCancelling(false);
    }
  }

  async function handleRetryFailed() {
    if (!businessId) return;
    setRetrying(true);
    setError("");
    try {
      await retryFailedOutputs(businessId, jobId);
      await loadJob(businessId);
      setNotice("Retrying only the failed outputs.");
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Could not retry failed outputs.");
    } finally {
      setRetrying(false);
    }
  }

  async function handleDownloadFile(assetId: string) {
    if (!businessId) return;
    try {
      const signed = await getAssetDownloadUrl(businessId, assetId);
      const a = document.createElement("a");
      a.href = signed.url;
      a.rel = "noopener noreferrer";
      a.click();
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Could not generate download link.");
    }
  }

  async function handleDownloadAll() {
    if (!businessId) return;
    setZipLoading(true);
    setNotice("");
    try {
      const res = await requestDownloadAllZip(businessId, jobId);
      setNotice(`${res.message} (${res.output_count} files queued)`);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Could not queue ZIP build.");
    } finally {
      setZipLoading(false);
    }
  }

  async function handleOpenShare(assetId: string | null) {
    if (!businessId || !assetId) return;
    setActiveShareAssetId(assetId);
    setShareOpen(true);
    try {
      const res = await createAssetShareLink(businessId, assetId);
      setShareUrl(res.share_url);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Could not create share link.");
    }
  }

  async function handleNativeShare() {
    if (typeof navigator !== "undefined" && navigator.share) {
      try {
        await navigator.share({
          title: "My Reelvani video",
          text: "Check out this reel made in Reelvani.",
          url: shareUrl || undefined,
        });
      } catch {
        // User dismissed share sheet.
      }
      return;
    }
    if (shareUrl && typeof navigator !== "undefined" && navigator.clipboard) {
      await navigator.clipboard.writeText(shareUrl);
      setNotice("7-day share link copied.");
    }
  }

  const pct = job?.progress_pct ?? 0;
  const radius = 52;
  const circumference = 2 * Math.PI * radius;
  const dashOffset = circumference - (Math.max(0, Math.min(100, pct)) / 100) * circumference;
  const isDone = job?.state === "done";
  const isPartial = job?.state === "partial";
  const isFailed = job?.state === "failed";
  const outputs = job?.outputs ?? [];
  const doneOutputs = outputs.filter((o) => o.state === "done");
  const failedOutputs = outputs.filter((o) => o.state === "failed");

  return (
    <main className="min-h-dvh bg-bg py-6 md:py-10">
      <Container size="default">
        <header className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wide text-ink-3">
              {isDone ? "P1-19 Ready" : isPartial ? "P1-21 Partial" : "P1-18 Progress"}
            </p>
            <h1 className="font-heading text-2xl font-extrabold text-ink md:text-3xl">
              {isDone
                ? "Your reel is ready"
                : isPartial
                  ? "Some files need a retry"
                  : isFailed
                    ? "Render paused"
                    : "Rendering your reel"}
            </h1>
          </div>
          <Link
            href={routes.studio}
            className="inline-flex min-h-[44px] items-center rounded-xl px-3 text-sm font-semibold text-ink-2 hover:text-ink"
          >
            Your Studio
          </Link>
        </header>

        {error ? (
          <p className="mt-4 rounded-xl border border-danger/30 bg-surface p-3 text-sm text-danger" role="alert">
            {error}
          </p>
        ) : null}
        {notice ? (
          <p className="mt-4 rounded-xl border border-ok/30 bg-surface p-3 text-sm text-ink" role="status">
            {notice}
          </p>
        ) : null}

        {!isDone ? (
          <section className="card-surface mt-5 p-6">
            <div className="flex flex-col items-center gap-6 md:flex-row">
              <div className="relative h-32 w-32 shrink-0" aria-label={`Progress ${pct}%`}>
                <svg className="h-32 w-32 -rotate-90" viewBox="0 0 120 120">
                  <circle cx="60" cy="60" r={radius} fill="none" stroke="#E5E7EB" strokeWidth="10" />
                  <circle
                    cx="60"
                    cy="60"
                    r={radius}
                    fill="none"
                    stroke={isFailed ? "#DC2626" : "#F97316"}
                    strokeWidth="10"
                    strokeDasharray={circumference}
                    strokeDashoffset={dashOffset}
                    strokeLinecap="round"
                  />
                </svg>
                <span className="absolute inset-0 flex items-center justify-center font-heading text-2xl font-extrabold text-ink">
                  {pct}%
                </span>
              </div>

              <div className="w-full space-y-2">
                {STAGES.map((stage) => {
                  const reached = pct >= stage.minPct || isDone;
                  return (
                    <div key={stage.id} className="flex items-center gap-2 text-sm">
                      <Badge tone={reached ? "ok" : "neutral"}>{reached ? "Done" : "Wait"}</Badge>
                      <span className={reached ? "font-semibold text-ink" : "text-ink-2"}>{stage.label}</span>
                    </div>
                  );
                })}
                {job?.friendly_message ? <p className="pt-1 text-sm text-ink-2">{job.friendly_message}</p> : null}
              </div>
            </div>

            {outputs.length > 0 ? (
              <div className="mt-6 space-y-3 border-t border-line pt-4">
                {outputs.map((out) => (
                  <div key={out.id} className="space-y-1">
                    <div className="flex items-center justify-between text-sm">
                      <span className="font-medium text-ink">{labelForOutput(out)}</span>
                      <Badge tone={out.state === "done" ? "ok" : out.state === "failed" ? "brand" : "neutral"}>
                        {out.state}
                      </Badge>
                    </div>
                    <div className="h-2 overflow-hidden rounded-full bg-line">
                      <div
                        className={`h-full transition-all ${out.state === "failed" ? "bg-danger" : "bg-brand"}`}
                        style={{ width: `${out.progress_pct ?? 0}%` }}
                      />
                    </div>
                  </div>
                ))}
              </div>
            ) : null}

            <div className="mt-6 flex flex-wrap items-center justify-between gap-3">
              {job?.project_id ? (
                <Link
                  href={routes.editor(job.project_id)}
                  className="inline-flex min-h-[44px] items-center rounded-xl px-3 text-sm font-semibold text-accent hover:underline"
                >
                  Keep editing while it renders
                </Link>
              ) : (
                <span />
              )}
              <div className="flex flex-wrap gap-2">
                {isPartial || isFailed ? (
                  <Button variant="primary" loading={retrying} onClick={handleRetryFailed}>
                    Retry failed outputs ({failedOutputs.length || "all"})
                  </Button>
                ) : null}
                {job && (job.state === "queued" || job.state === "running") ? (
                  <Button variant="secondary" onClick={() => setCancelOpen(true)}>
                    Cancel
                  </Button>
                ) : null}
              </div>
            </div>
          </section>
        ) : null}

        {isDone || doneOutputs.length > 0 ? (
          <section className="mt-5 grid gap-5 md:grid-cols-12">
            <div className="rounded-3xl bg-stage p-4 md:col-span-5">
              <div className="aspect-[9/16] w-full overflow-hidden rounded-2xl bg-black/50">
                {previewUrl ? (
                  <video src={previewUrl} controls playsInline className="h-full w-full object-contain" />
                ) : (
                  <div className="flex h-full items-center justify-center text-sm text-white/70">
                    9:16 Preview ready
                  </div>
                )}
              </div>
            </div>

            <div className="card-surface flex flex-col justify-between p-5 md:col-span-7">
              <div>
                <h2 className="font-heading text-lg font-bold text-ink">Downloads</h2>
                <p className="mt-1 text-sm text-ink-2">{REASSURANCE}</p>
                <div className="mt-4 space-y-2">
                  {doneOutputs.map((out) => (
                    <div
                      key={out.id}
                      className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-line p-3"
                    >
                      <span className="text-sm font-semibold text-ink">{labelForOutput(out)}</span>
                      <div className="flex gap-2">
                        {out.asset_id ? (
                          <Button variant="secondary" onClick={() => void handleDownloadFile(out.asset_id!)}>
                            Download
                          </Button>
                        ) : null}
                      </div>
                    </div>
                  ))}
                </div>
              </div>

              <div className="mt-5 flex flex-wrap gap-3">
                <Button
                  variant="primary"
                  size="lg"
                  onClick={() => void handleOpenShare(activeShareAssetId ?? doneOutputs[0]?.asset_id ?? null)}
                >
                  Share
                </Button>
                <Button variant="secondary" size="lg" loading={zipLoading} onClick={() => void handleDownloadAll()}>
                  Download all (ZIP)
                </Button>
              </div>
            </div>
          </section>
        ) : null}

        <Sheet open={cancelOpen} onClose={() => setCancelOpen(false)} title="Cancel this render?">
          <p className="text-sm text-ink-2">
            We will stop between stages and keep any files that already finished.
          </p>
          <div className="mt-4 flex justify-end gap-2">
            <Button variant="ghost" onClick={() => setCancelOpen(false)}>
              Keep rendering
            </Button>
            <Button variant="secondary" loading={cancelling} onClick={() => void handleCancel()}>
              Yes, stop render
            </Button>
          </div>
        </Sheet>

        <Sheet open={shareOpen} onClose={() => setShareOpen(false)} title="Share your reel (P1-22)">
          <p className="text-sm text-ink-2">{REASSURANCE}</p>
          <div className="mt-4 grid grid-cols-2 gap-2">
            {SHARE_CHANNELS.map((ch) => (
              <Button
                key={ch.id}
                variant="secondary"
                onClick={() => {
                  if (ch.href && shareUrl) {
                    window.open(ch.href(shareUrl), "_blank", "noopener,noreferrer");
                  } else {
                    void handleNativeShare();
                  }
                }}
              >
                {ch.label}
              </Button>
            ))}
            <Button
              variant="secondary"
              onClick={() => {
                if (shareUrl && navigator.clipboard) {
                  void navigator.clipboard.writeText(shareUrl);
                  setNotice("7-day share link copied.");
                }
              }}
            >
              Copy link
            </Button>
            <Button variant="secondary" onClick={() => void handleNativeShare()}>
              More
            </Button>
          </div>
          {shareUrl ? (
            <p className="mt-3 break-all rounded-xl bg-bg p-2.5 text-xs text-ink-2">
              7-day signed link: {shareUrl}
            </p>
          ) : null}
        </Sheet>
      </Container>
    </main>
  );
}
