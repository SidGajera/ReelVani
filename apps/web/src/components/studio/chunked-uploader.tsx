"use client";

import { useRef, useState } from "react";
import Link from "next/link";
import {
  ApiError,
  completeAssetUpload,
  createAssetUpload,
  getActiveBusinessId,
  uploadPartWithProgress,
  type UploadCreateResponse,
} from "@/lib/api-client";
import { routes } from "@/lib/routes";
import { Badge, Button, Container } from "@/components/ui";
import { BrandMarkIcon } from "@/components/ui/icons";

const MAX_BYTES = 500 * 1024 * 1024;

type UploadState = "idle" | "uploading" | "paused" | "done" | "error";

export function ChunkedUploader() {
  const [file, setFile] = useState<File | null>(null);
  const [uploadMeta, setUploadMeta] = useState<UploadCreateResponse | null>(null);
  const [completedParts, setCompletedParts] = useState<Map<number, string>>(new Map());
  const [progressPct, setProgressPct] = useState(0);
  const [state, setState] = useState<UploadState>("idle");
  const [message, setMessage] = useState("");
  const abortRef = useRef<AbortController | null>(null);

  // Record with guide state (MediaRecorder + 9:16 safe-zone overlay)
  const videoRef = useRef<HTMLVideoElement | null>(null);
  const recorderRef = useRef<MediaRecorder | null>(null);
  const streamRef = useRef<MediaStream | null>(null);
  const recordedChunksRef = useRef<Blob[]>([]);
  const [recording, setRecording] = useState(false);

  async function runUpload(targetFile: File, meta: UploadCreateResponse, existingParts: Map<number, string>) {
    const businessId = getActiveBusinessId();
    if (!businessId) {
      setState("error");
      setMessage("Select a business first under Your businesses.");
      return;
    }

    const controller = new AbortController();
    abortRef.current = controller;
    setState("uploading");
    setMessage("");

    const partMap = new Map(existingParts);
    let uploadedBytes = 0;
    for (const part of meta.parts) {
      if (partMap.has(part.part_number)) {
        const start = (part.part_number - 1) * meta.part_size_bytes;
        uploadedBytes += Math.min(meta.part_size_bytes, targetFile.size - start);
      }
    }

    try {
      for (const part of meta.parts) {
        if (partMap.has(part.part_number)) continue;
        const start = (part.part_number - 1) * meta.part_size_bytes;
        const end = Math.min(targetFile.size, start + meta.part_size_bytes);
        const blob = targetFile.slice(start, end);

        let etag = "";
        for (let attempt = 1; attempt <= 2; attempt += 1) {
          try {
            etag = await uploadPartWithProgress(
              part.url,
              blob,
              (loaded) => {
                setProgressPct(Math.min(99, Math.round(((uploadedBytes + loaded) / targetFile.size) * 100)));
              },
              controller.signal,
            );
            break;
          } catch (err) {
            if ((err as Error).message === "aborted") {
              setState("paused");
              setMessage("Upload paused. Tap Resume anytime.");
              return;
            }
            if (attempt === 2) throw err;
          }
        }
        uploadedBytes += blob.size;
        partMap.set(part.part_number, etag);
        setCompletedParts(new Map(partMap));
      }

      await completeAssetUpload(businessId, meta.asset_id, {
        upload_id: meta.upload_id,
        parts: Array.from(partMap.entries()).map(([part_number, etag]) => ({ part_number, etag })),
      });
      setProgressPct(100);
      setState("done");
      setMessage("Uploaded safely. Verification, proxy transcode, and thumbnails are queued.");
    } catch (err) {
      setState("error");
      setMessage(err instanceof ApiError ? err.user.message : "Upload interrupted. Tap Retry to resume.");
    }
  }

  async function handleStartUpload() {
    if (!file) return;
    if (file.size > MAX_BYTES) {
      setState("error");
      setMessage("Source video must be 500 MB or smaller.");
      return;
    }
    const businessId = getActiveBusinessId();
    if (!businessId) {
      setState("error");
      setMessage("Select a business first under Your businesses.");
      return;
    }
    setMessage("");
    try {
      const meta =
        uploadMeta ??
        (await createAssetUpload(businessId, {
          kind: file.type.startsWith("image/") ? "source_image" : "source_video",
          mime: file.type || "video/mp4",
          bytes: file.size,
        }));
      setUploadMeta(meta);
      await runUpload(file, meta, completedParts);
    } catch (err) {
      setState("error");
      setMessage(err instanceof ApiError ? err.user.message : "Could not start upload.");
    }
  }

  function handlePause() {
    abortRef.current?.abort();
  }

  async function handleStartRecording() {
    try {
      const stream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: "user", aspectRatio: 9 / 16 },
        audio: true,
      });
      streamRef.current = stream;
      if (videoRef.current) {
        videoRef.current.srcObject = stream;
        await videoRef.current.play();
      }
      recordedChunksRef.current = [];
      const rec = new MediaRecorder(stream);
      rec.ondataavailable = (ev) => {
        if (ev.data.size > 0) recordedChunksRef.current.push(ev.data);
      };
      rec.onstop = () => {
        const blob = new Blob(recordedChunksRef.current, { type: "video/webm" });
        const recordedFile = new File([blob], "recorded-reel.webm", { type: "video/webm" });
        setFile(recordedFile);
        setUploadMeta(null);
        setCompletedParts(new Map());
        setProgressPct(0);
        setState("idle");
        setMessage("Clip recorded. Ready to upload.");
        stream.getTracks().forEach((t) => t.stop());
        streamRef.current = null;
      };
      recorderRef.current = rec;
      rec.start();
      setRecording(true);
    } catch {
      setMessage("Camera permission is needed to record with the 9:16 guide.");
    }
  }

  function handleStopRecording() {
    recorderRef.current?.stop();
    setRecording(false);
  }

  return (
    <main className="min-h-dvh bg-bg py-6 md:py-10">
      <Container size="default">
        <header className="flex items-center justify-between gap-3">
          <Link href={routes.gallery} className="flex items-center gap-2.5">
            <BrandMarkIcon className="h-8 w-8" />
            <span className="font-heading text-lg font-extrabold text-ink">Your Studio</span>
          </Link>
          <Link
            href={routes.gallery}
            className="inline-flex min-h-[44px] items-center rounded-xl px-3 text-sm font-semibold text-ink-2 hover:text-ink"
          >
            Gallery
          </Link>
        </header>

        <div className="mt-6 grid gap-6 md:grid-cols-12 md:items-start">
          <section className="card-surface p-6 md:col-span-7 md:p-8">
            <div className="flex items-center justify-between gap-2">
              <Badge tone="accent">P1-07 Upload</Badge>
              <span className="text-xs text-ink-3">Max 500 MB / 3 min</span>
            </div>
            <h1 className="mt-3 font-heading text-2xl font-extrabold text-ink md:text-3xl">
              Import your clip
            </h1>
            <p className="mt-2 text-sm text-ink-2">
              Chunked upload sends video straight to storage so your connection can pause and resume safely.
            </p>

            <label
              htmlFor="clip-file"
              className="mt-5 flex min-h-[120px] cursor-pointer flex-col items-center justify-center rounded-2xl border-2 border-dashed border-border-strong bg-bg px-4 py-6 text-center hover:border-accent"
            >
              <span className="font-heading text-base font-bold text-ink">
                {file ? file.name : "Choose MP4, MOV, WebM, JPG, PNG, or WebP"}
              </span>
              <span className="mt-1 text-xs text-ink-3">
                {file ? `${(file.size / (1024 * 1024)).toFixed(1)} MB selected` : "Tap to browse files"}
              </span>
            </label>
            <input
              id="clip-file"
              type="file"
              accept="video/mp4,video/quicktime,video/webm,image/jpeg,image/png,image/webp"
              onChange={(e) => {
                const f = e.target.files?.[0] ?? null;
                setFile(f);
                setUploadMeta(null);
                setCompletedParts(new Map());
                setProgressPct(0);
                setState("idle");
                setMessage("");
              }}
              className="sr-only"
            />

            <div className="mt-5">
              <div className="flex items-center justify-between text-xs font-semibold text-ink-2">
                <span>Upload progress</span>
                <span>{progressPct}%</span>
              </div>
              <div className="mt-1.5 h-2.5 w-full overflow-hidden rounded-full bg-bg">
                <div
                  className="h-full rounded-full bg-accent transition-all"
                  style={{ width: `${progressPct}%` }}
                />
              </div>
            </div>

            {message ? (
              <p className="mt-4 rounded-xl bg-accent-soft px-4 py-3 text-sm text-ink">{message}</p>
            ) : null}

            <div className="mt-6 flex flex-wrap gap-3">
              {state === "uploading" ? (
                <Button variant="secondary" size="lg" onClick={handlePause}>
                  Pause
                </Button>
              ) : (
                <Button
                  variant="primary"
                  size="lg"
                  disabled={!file}
                  onClick={() => void handleStartUpload()}
                >
                  {state === "paused" || state === "error" ? "Resume / Retry" : "Start upload"}
                </Button>
              )}
              {state === "done" ? (
                <Link
                  href={routes.gallery}
                  className="inline-flex min-h-[48px] items-center rounded-2xl border border-line bg-surface px-5 text-sm font-semibold text-ink hover:bg-bg"
                >
                  Open gallery
                </Link>
              ) : null}
            </div>
            <p className="mt-5 text-xs text-ink-3">
              Nothing posts without your approval. Easy undo anytime.
            </p>
          </section>

          <section className="rounded-3xl bg-stage p-5 text-white md:col-span-5">
            <div className="flex items-center justify-between">
              <span className="text-xs font-semibold uppercase tracking-wide text-white/80">
                P1-07b Record with guide
              </span>
              <span className="rounded-full bg-accent px-2.5 py-0.5 text-xs font-semibold">
                9:16 Safe Zone
              </span>
            </div>

            <div className="relative mt-4 aspect-[9/16] max-h-[420px] w-full overflow-hidden rounded-2xl bg-black">
              <video
                ref={videoRef}
                muted
                playsInline
                className="h-full w-full object-cover"
              />
              {/* 9:16 Safe-zone overlay */}
              <div
                aria-hidden="true"
                className="pointer-events-none absolute inset-x-[10%] inset-y-[14%] rounded-xl border-2 border-dashed border-white/60"
              />
              <span className="pointer-events-none absolute bottom-4 left-1/2 -translate-x-1/2 rounded-full bg-black/60 px-3 py-1 text-[11px] font-medium text-white/90">
                Keep face and product inside box
              </span>
            </div>

            <div className="mt-4 flex justify-center">
              <button
                type="button"
                onClick={recording ? handleStopRecording : () => void handleStartRecording()}
                className="inline-flex min-h-[48px] items-center justify-center rounded-full border-2 border-white px-6 text-sm font-bold text-white hover:bg-white/10"
              >
                {recording ? "Stop recording" : "Record with guide"}
              </button>
            </div>
          </section>
        </div>
      </Container>
    </main>
  );
}
