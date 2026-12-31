"use client";

import { useEffect, useMemo, useRef, useState } from "react";
import Link from "next/link";
import {
  ApiError,
  analyzeProject,
  applyProjectSuggestion,
  fetchProjectEdl,
  fetchProjectSuggestions,
  getActiveBusinessId,
  getAssetSignedUrl,
  previewEditInstruction,
  saveProjectEdl,
  type EdlDocument,
  type SuggestionItem,
} from "@/lib/api-client";
import { routes } from "@/lib/routes";
import { Badge, Button, Container, Skeleton } from "@/components/ui";
import { BrandMarkIcon } from "@/components/ui/icons";

export interface VideoEditorProps {
  projectId: string;
}

export function VideoEditor({ projectId }: VideoEditorProps) {
  const videoRef = useRef<HTMLVideoElement | null>(null);
  const [edl, setEdl] = useState<EdlDocument | null>(null);
  const [edlVersion, setEdlVersion] = useState<number>(1);
  const [history, setHistory] = useState<EdlDocument[]>([]);
  const [future, setFuture] = useState<EdlDocument[]>([]);
  const [proxyUrl, setProxyUrl] = useState<string>("");
  const [currentMs, setCurrentMs] = useState<number>(0);
  const [suggestions, setSuggestions] = useState<SuggestionItem[]>([]);
  const [hookScore, setHookScore] = useState<number | null>(null);
  const [hookFix, setHookFix] = useState<string | null>(null);
  const [instruction, setInstruction] = useState("");
  const [previewSug, setPreviewSug] = useState<SuggestionItem | null>(null);
  const [loading, setLoading] = useState(true);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  useEffect(() => {
    let alive = true;
    async function load() {
      const bizId = getActiveBusinessId();
      if (!bizId) {
        if (!alive) return;
        setLoading(false);
        setError("Select a business first under Your businesses.");
        return;
      }
      try {
        const [edlRes, sugRes] = await Promise.all([
          fetchProjectEdl(bizId, projectId),
          fetchProjectSuggestions(bizId, projectId),
        ]);
        if (!alive) return;
        setEdl(edlRes.edl);
        setEdlVersion(edlRes.edl_version);
        setSuggestions(sugRes.items ?? []);
        setHookScore(sugRes.hook_score ?? null);
        setHookFix(sugRes.hook_fix ?? null);
        const firstAsset = edlRes.edl.video_clips?.[0]?.source_asset_id;
        if (firstAsset) {
          try {
            const signed = await getAssetSignedUrl(bizId, firstAsset);
            if (alive) setProxyUrl(signed.url);
          } catch {
            // Proxy preview stays optional when asset is still processing.
          }
        }
      } catch (err) {
        if (!alive) return;
        setError(err instanceof ApiError ? err.user.message : "Could not load editor.");
      } finally {
        if (alive) setLoading(false);
      }
    }
    void load();
    return () => {
      alive = false;
    };
  }, [projectId]);

  const activeClip = edl?.video_clips?.[0] ?? null;

  const activeZoomScale = useMemo(() => {
    if (!activeClip?.crop_keyframes?.length) return 1.0;
    const hit = activeClip.crop_keyframes.find(
      (k) => currentMs >= k.at_ms && currentMs <= k.at_ms + 1800,
    );
    return hit?.scale ?? 1.0;
  }, [activeClip, currentMs]);

  const activeCaption = useMemo(() => {
    const words = edl?.captions?.words ?? [];
    return words
      .filter((w) => currentMs >= w.start_ms - 150 && currentMs <= w.end_ms + 300)
      .map((w) => w.text)
      .join(" ");
  }, [edl, currentMs]);

  function pushEdl(next: EdlDocument) {
    if (edl) {
      setHistory((prev) => [...prev.slice(-19), edl]);
      setFuture([]);
    }
    setEdl(next);
  }

  function handleUndo() {
    if (history.length === 0 || !edl) return;
    const previous = history[history.length - 1];
    if (!previous) return;
    setHistory((prev) => prev.slice(0, -1));
    setFuture((prev) => [edl, ...prev]);
    setEdl(previous);
  }

  function handleRedo() {
    if (future.length === 0 || !edl) return;
    const next = future[0];
    if (!next) return;
    setFuture((prev) => prev.slice(1));
    setHistory((prev) => [...prev, edl]);
    setEdl(next);
  }

  function handleTimeUpdate() {
    const vid = videoRef.current;
    if (!vid || !activeClip) return;
    const ms = Math.round(vid.currentTime * 1000);
    setCurrentMs(ms);
    if (vid.playbackRate !== (activeClip.speed ?? 1)) {
      vid.playbackRate = activeClip.speed ?? 1;
    }
    if (ms < activeClip.in_ms) {
      vid.currentTime = activeClip.in_ms / 1000;
    } else if (ms > activeClip.out_ms) {
      vid.pause();
      vid.currentTime = activeClip.in_ms / 1000;
    }
  }

  async function handleSave() {
    const bizId = getActiveBusinessId();
    if (!bizId || !edl) return;
    setError("");
    setMessage("");
    try {
      const saved = await saveProjectEdl(bizId, projectId, edlVersion, edl);
      setEdl(saved.edl);
      setEdlVersion(saved.edl_version);
      setMessage(`Saved edits (version ${saved.edl_version}). Source video untouched.`);
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Could not save edits.");
    }
  }

  async function handleAnalyze() {
    const bizId = getActiveBusinessId();
    if (!bizId || !edl) return;
    setError("");
    try {
      await analyzeProject(bizId, projectId, edl.captions?.language ?? "gu");
      setMessage("Analysis queued (transcription, pauses, jump cuts, punch-in, and hook check).");
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Could not queue analysis.");
    }
  }

  async function handlePreviewInstruction(e: React.FormEvent) {
    e.preventDefault();
    const bizId = getActiveBusinessId();
    if (!bizId || !instruction.trim()) return;
    setError("");
    try {
      const res = await previewEditInstruction(bizId, projectId, instruction.trim());
      setPreviewSug(res.suggestion);
      setMessage("Preview ready. Approve to apply to your EDL.");
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Could not prepare edit preview.");
    }
  }

  async function handleApply(sid: string) {
    const bizId = getActiveBusinessId();
    if (!bizId) return;
    setError("");
    try {
      const res = await applyProjectSuggestion(bizId, projectId, sid);
      pushEdl(res.edl);
      setEdlVersion(res.edl_version);
      setPreviewSug(null);
      setSuggestions((prev) => prev.map((s) => (s.id === sid ? { ...s, applied: true } : s)));
      setMessage("Applied non-destructively to EDL. Easy undo anytime.");
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Could not apply suggestion.");
    }
  }

  function applyOneTapStyle(preset: "clean_bottom" | "warm_pill" | "crisp_card" | "kesar") {
    if (!edl) return;
    pushEdl({
      ...edl,
      captions: { ...(edl.captions ?? { language: "gu", words: [], highlight_hex: "#059669" }), style_preset: preset },
    });
  }

  function applyEqPreset(preset: "natural" | "voice_clarity" | "warm") {
    if (!edl) return;
    pushEdl({
      ...edl,
      audio: {
        ...(edl.audio ?? {
          ducking_enabled: true,
          ducking_db: -12,
          voiceover_source: "none",
          tts_user_confirmed: false,
          voice_clone_detected: false,
        }),
        eq_preset: preset,
      },
    });
    // Client-side Web Audio API EQ preview hint
    try {
      if (typeof window !== "undefined" && videoRef.current) {
        const AudioCtx = window.AudioContext;
        if (AudioCtx) {
          setMessage(`Audio EQ preview set to ${preset.replaceAll("_", " ")} (targets -14 LUFS on export).`);
        }
      }
    } catch {
      // Web Audio preview unavailable on headless browser
    }
  }

  if (loading) {
    return (
      <main className="min-h-dvh bg-bg py-8">
        <Container size="default">
          <Skeleton className="h-[520px] w-full rounded-3xl" />
        </Container>
      </main>
    );
  }

  const tailoredText = edl?.overlays?.tailored_for_mark?.text ?? "Tailored for Your Studio";
  const showTailored = edl?.overlays?.tailored_for_mark?.enabled !== false;

  return (
    <main className="min-h-dvh bg-bg py-5 md:py-8">
      <Container size="default">
        <header className="flex flex-wrap items-center justify-between gap-3">
          <Link href={routes.gallery} className="flex items-center gap-2.5">
            <BrandMarkIcon className="h-8 w-8" />
            <span className="font-heading text-lg font-extrabold text-ink">Editor</span>
          </Link>
          <div className="flex flex-wrap items-center gap-2">
            <Button variant="ghost" disabled={history.length === 0} onClick={handleUndo}>
              Undo
            </Button>
            <Button variant="ghost" disabled={future.length === 0} onClick={handleRedo}>
              Redo
            </Button>
            <Button variant="secondary" onClick={() => void handleSave()}>
              Save v{edlVersion}
            </Button>
          </div>
        </header>

        {message ? (
          <p className="mt-4 rounded-xl bg-ok-soft px-4 py-2.5 text-sm font-medium text-ink">
            {message}
          </p>
        ) : null}
        {error ? (
          <p className="mt-4 rounded-xl bg-danger-soft px-4 py-2.5 text-sm font-medium text-danger">
            {error}
          </p>
        ) : null}

        <div className="mt-5 grid gap-6 md:grid-cols-12 md:items-start">
          {/* Obsidian 9:16 video stage (ONLY obsidian area per design rules) */}
          <section className="rounded-3xl bg-stage p-4 text-white md:col-span-5">
            <div className="relative mx-auto aspect-[9/16] max-h-[500px] w-full overflow-hidden rounded-2xl bg-black">
              {proxyUrl ? (
                <video
                  ref={videoRef}
                  src={proxyUrl}
                  controls
                  playsInline
                  onTimeUpdate={handleTimeUpdate}
                  className="h-full w-full object-cover transition-transform duration-200"
                  style={{ transform: `scale(${activeZoomScale})` }}
                />
              ) : (
                <div className="flex h-full flex-col items-center justify-center p-6 text-center text-sm text-white/70">
                  <p>Client-side 9:16 proxy preview</p>
                  <p className="mt-1 text-xs">No server render required while editing.</p>
                </div>
              )}

              {/* Preview-only mark: NEVER rendered into exported MP4s */}
              {showTailored ? (
                <span className="pointer-events-none absolute left-3 top-3 rounded-full bg-black/60 px-3 py-1 text-[11px] font-semibold text-white">
                  {tailoredText}
                </span>
              ) : null}

              {activeCaption ? (
                <p className="pointer-events-none absolute inset-x-4 bottom-12 rounded-xl bg-black/65 px-3 py-2 text-center text-sm font-bold text-white">
                  {activeCaption}
                </p>
              ) : null}
            </div>
            <p className="mt-3 text-center text-[11px] text-white/70">
              Preview only. Nothing posts without your approval. Easy undo anytime.
            </p>
          </section>

          {/* Controls, timeline, one-tap tools, typed instruction box */}
          <section className="space-y-5 md:col-span-7">
            <div className="card-surface p-5">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <h1 className="font-heading text-xl font-extrabold text-ink">
                  Timeline & tools
                </h1>
                <Button variant="primary" onClick={() => void handleAnalyze()}>
                  Analyze clip
                </Button>
              </div>

              {/* Simple client-side timeline bar */}
              <div className="mt-4 rounded-2xl border border-line bg-bg p-3">
                <div className="flex items-center justify-between text-xs text-ink-2">
                  <span>In: {((activeClip?.in_ms ?? 0) / 1000).toFixed(1)}s</span>
                  <span>Playhead: {(currentMs / 1000).toFixed(1)}s</span>
                  <span>Out: {((activeClip?.out_ms ?? 15000) / 1000).toFixed(1)}s</span>
                </div>
                <div className="mt-2 h-6 w-full overflow-hidden rounded-lg bg-line">
                  <div className="flex h-full items-center bg-accent/25 px-2 text-[11px] font-semibold text-ink">
                    {activeClip ? `Clip ${activeClip.id} (${activeClip.speed ?? 1}x)` : "No clips yet"}
                  </div>
                </div>
              </div>

              <div className="mt-4 flex flex-wrap gap-2">
                {(["clean_bottom", "warm_pill", "crisp_card", "kesar"] as const).map((preset) => (
                  <Button
                    key={preset}
                    variant={edl?.captions?.style_preset === preset ? "secondary" : "ghost"}
                    onClick={() => applyOneTapStyle(preset)}
                  >
                    {preset === "kesar" ? "Kesar gold" : preset.replaceAll("_", " ")}
                  </Button>
                ))}
              </div>

              <div className="mt-4 flex flex-wrap items-center gap-2 border-t border-line pt-4">
                <span className="text-xs font-semibold text-ink-2">Audio EQ & ducking:</span>
                {(["voice_clarity", "warm", "natural"] as const).map((eq) => (
                  <Button
                    key={eq}
                    variant={edl?.audio?.eq_preset === eq ? "secondary" : "ghost"}
                    onClick={() => applyEqPreset(eq)}
                  >
                    {eq.replaceAll("_", " ")}
                  </Button>
                ))}
                <Badge tone="neutral">-14 LUFS target</Badge>
              </div>
              <p className="mt-2 text-xs text-ink-3">
                Voiceover: record your own voice or opt in to AI narration (Zero-AI Face Lock: never clones any voice).
                Music comes from the licensed library only.
              </p>
            </div>

            {/* P1-16 Hook check card */}
            {hookScore !== null ? (
              <div className="card-surface p-5">
                <div className="flex items-center justify-between">
                  <h2 className="font-heading text-lg font-bold text-ink">First 3s hook check</h2>
                  <Badge tone={hookScore >= 75 ? "ok" : "neutral"}>{hookScore}/100</Badge>
                </div>
                <p className="mt-2 text-sm text-ink-2">{hookFix}</p>
              </div>
            ) : null}

            {/* Typed instruction box with approval preview */}
            <div className="card-surface p-5">
              <h2 className="font-heading text-lg font-bold text-ink">Ask for an edit</h2>
              <p className="mt-1 text-xs text-ink-2">
                Try &quot;cut the pauses&quot; or &quot;zoom on the price&quot;. You always preview before applying.
              </p>
              <form onSubmit={(e) => void handlePreviewInstruction(e)} className="mt-3 flex flex-col gap-2 sm:flex-row">
                <input
                  type="text"
                  value={instruction}
                  onChange={(e) => setInstruction(e.target.value)}
                  placeholder="cut the pauses"
                  className="min-h-[44px] flex-1 rounded-xl border border-line bg-bg px-3.5 text-sm text-ink focus:border-accent focus:outline-none"
                />
                <Button type="submit" variant="secondary">
                  Preview edit
                </Button>
              </form>

              {previewSug ? (
                <div className="mt-4 rounded-xl border border-accent/30 bg-accent-soft p-4">
                  <p className="font-semibold text-ink">{previewSug.title}</p>
                  <p className="mt-1 text-sm text-ink-2">{previewSug.description}</p>
                  <div className="mt-3 flex gap-2">
                    <Button variant="secondary" onClick={() => void handleApply(previewSug.id)}>
                      Approve & apply
                    </Button>
                    <Button variant="ghost" onClick={() => setPreviewSug(null)}>
                      Dismiss
                    </Button>
                  </div>
                </div>
              ) : null}
            </div>

            {/* Suggested cuts & punch-ins */}
            {suggestions.length > 0 ? (
              <div className="card-surface p-5">
                <h2 className="font-heading text-lg font-bold text-ink">Suggestions</h2>
                <div className="mt-3 space-y-2.5">
                  {suggestions.map((s) => (
                    <div
                      key={s.id}
                      className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-line px-4 py-3"
                    >
                      <div>
                        <p className="font-semibold text-ink">{s.title}</p>
                        <p className="text-xs text-ink-2">{s.description}</p>
                      </div>
                      {s.applied ? (
                        <Badge tone="ok">Applied</Badge>
                      ) : (
                        <Button variant="secondary" onClick={() => void handleApply(s.id)}>
                          Apply
                        </Button>
                      )}
                    </div>
                  ))}
                </div>
              </div>
            ) : null}
          </section>
        </div>
      </Container>
    </main>
  );
}
