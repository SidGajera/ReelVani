"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import {
  ApiError,
  fetchUsage,
  generateProject,
  getActiveBusinessId,
  runPolicyCheck,
  type GenerateOptions,
  type PolicyCheckResponse,
  type UsageResponse,
} from "@/lib/api-client";
import { routes } from "@/lib/routes";
import { Badge, Button, Container } from "@/components/ui";

const REASSURANCE = "Nothing posts without your approval. Easy undo anytime.";

interface OptionRow {
  key: keyof Omit<GenerateOptions, "reel_9_16">;
  label: string;
  helper: string;
  studioRecommended?: boolean;
}

const OPTION_ROWS: OptionRow[] = [
  { key: "square_1_1", label: "Square 1:1", helper: "Feed posts on Instagram and LinkedIn" },
  { key: "cover_with_logo", label: "Cover image with logo", helper: "Ready-to-set grid thumbnail" },
  { key: "srt", label: "Captions file (.srt)", helper: "Upload anywhere as subtitles" },
  { key: "mp3", label: "Audio only (.mp3)", helper: "Normalized to -14 LUFS" },
  { key: "hindi_version", label: "Hindi version", helper: "Devanagari captions variant", studioRecommended: true },
  { key: "english_version", label: "English version", helper: "English captions variant", studioRecommended: true },
  { key: "hook_variants", label: "3 hook variants", helper: "Test which opening gets watched", studioRecommended: true },
];

export function GenerateOptionsView({ projectId }: { projectId: string }) {
  const router = useRouter();
  const [businessId, setBusinessId] = useState("");
  const [planCode, setPlanCode] = useState<"free" | "studio">("free");
  const [usage, setUsage] = useState<UsageResponse | null>(null);
  const [options, setOptions] = useState<GenerateOptions>({
    reel_9_16: true,
    square_1_1: false,
    cover_with_logo: true,
    srt: true,
    mp3: false,
    hindi_version: false,
    english_version: false,
    hook_variants: false,
  });
  const [policy, setPolicy] = useState<PolicyCheckResponse | null>(null);
  const [checkingPolicy, setCheckingPolicy] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");

  useEffect(() => {
    let active = true;
    async function init() {
      const biz = getActiveBusinessId();
      if (!biz) {
        if (active) setError("Pick a business first to generate your reel.");
        return;
      }
      if (active) setBusinessId(biz);
      const [usageRes, policyRes] = await Promise.allSettled([
        fetchUsage(biz),
        runPolicyCheck(biz, projectId),
      ]);
      if (!active) return;
      if (usageRes.status === "fulfilled") {
        setUsage(usageRes.value);
        const resolvedPlan = usageRes.value.plan_code === "studio" ? "studio" : "free";
        applyPlanDefault(resolvedPlan);
      }
      if (policyRes.status === "fulfilled") {
        setPolicy(policyRes.value);
      }
    }
    void init();
    return () => {
      active = false;
    };
  }, [projectId]);

  function applyPlanDefault(nextPlan: "free" | "studio") {
    setPlanCode(nextPlan);
    if (nextPlan === "studio") {
      setOptions({
        reel_9_16: true,
        square_1_1: true,
        cover_with_logo: true,
        srt: true,
        mp3: false,
        hindi_version: true,
        english_version: true,
        hook_variants: true,
      });
    } else {
      setOptions({
        reel_9_16: true,
        square_1_1: false,
        cover_with_logo: true,
        srt: true,
        mp3: false,
        hindi_version: false,
        english_version: false,
        hook_variants: false,
      });
    }
  }

  function toggleOption(key: keyof Omit<GenerateOptions, "reel_9_16">) {
    setOptions((prev) => ({ ...prev, [key]: !prev[key] }));
  }

  async function handleRecheckPolicy() {
    if (!businessId) return;
    setCheckingPolicy(true);
    setError("");
    try {
      const res = await runPolicyCheck(businessId, projectId);
      setPolicy(res);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Could not check Policy Shield.");
    } finally {
      setCheckingPolicy(false);
    }
  }

  async function handleGenerate() {
    if (!businessId || policy?.blocks_export) return;
    setSubmitting(true);
    setError("");
    try {
      const key = `web-${projectId.slice(0, 8)}-${Date.now()}`;
      const res = await generateProject(businessId, projectId, key, options);
      router.push(routes.progress(res.job_id));
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Could not start render right now.");
      setSubmitting(false);
    }
  }

  const selectedCount =
    1 +
    (options.square_1_1 ? 1 : 0) +
    (options.cover_with_logo ? 1 : 0) +
    (options.srt ? 1 : 0) +
    (options.mp3 ? 1 : 0) +
    (options.hindi_version ? 1 : 0) +
    (options.english_version ? 1 : 0) +
    (options.hook_variants ? 3 : 0);

  return (
    <main className="min-h-dvh bg-bg py-6 md:py-10">
      <Container size="default">
        <header className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wide text-ink-3">P1-17 Export</p>
            <h1 className="font-heading text-2xl font-extrabold text-ink md:text-3xl">
              Choose outputs
            </h1>
          </div>
          <Link
            href={routes.editor(projectId)}
            className="inline-flex min-h-[44px] items-center rounded-xl px-3 text-sm font-semibold text-ink-2 hover:text-ink"
          >
            Back to editor
          </Link>
        </header>

        <section className="card-surface mt-5 p-5" aria-label="Plan defaults">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h2 className="font-heading text-base font-bold text-ink">Plan preset</h2>
              <p className="text-sm text-ink-2">
                {planCode === "free"
                  ? "Free plan: includes subtle Reelvani mark on exported video."
                  : "Studio plan: watermark-free defaults with language and hook variants."}
                {usage
                  ? usage.limit === null
                    ? " (Unlimited videos)"
                    : ` (${usage.used}/${usage.limit} used this period)`
                  : ""}
              </p>
            </div>
            <div className="flex gap-2">
              <Button
                variant={planCode === "free" ? "secondary" : "ghost"}
                onClick={() => applyPlanDefault("free")}
              >
                Free default
              </Button>
              <Button
                variant={planCode === "studio" ? "secondary" : "ghost"}
                onClick={() => applyPlanDefault("studio")}
              >
                Studio default
              </Button>
            </div>
          </div>
        </section>

        <section
          className="mt-4 rounded-2xl border border-accent/25 bg-accent-soft p-5"
          aria-label="Policy Shield status"
        >
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div className="flex items-center gap-2">
              <Badge tone="accent">Policy Shield</Badge>
              <span className="text-sm font-semibold text-ink">
                {policy
                  ? policy.result === "clear"
                    ? "All clear to export"
                    : policy.result === "warn"
                      ? "Warnings found (export still allowed)"
                      : "Fix required before export"
                  : "Checking your reel..."}
              </span>
            </div>
            <Button variant="secondary" loading={checkingPolicy} onClick={handleRecheckPolicy}>
              Re-check
            </Button>
          </div>
          {policy && policy.findings.length > 0 ? (
            <ul className="mt-3 space-y-2">
              {policy.findings.map((f) => (
                <li key={`${f.code}-${f.matched_text ?? ""}`} className="rounded-xl bg-surface p-3 text-sm">
                  <div className="flex items-center gap-2">
                    <Badge tone={f.severity === "block" ? "brand" : "gold"}>{f.severity}</Badge>
                    <span className="font-semibold text-ink">{f.title}</span>
                  </div>
                  <p className="mt-1 text-ink-2">{f.message}</p>
                  <p className="mt-0.5 text-xs text-ink-3">{f.suggestion}</p>
                </li>
              ))}
            </ul>
          ) : null}
        </section>

        <section className="card-surface mt-4 divide-y divide-line" aria-label="Output checkboxes">
          <label className="flex min-h-[60px] items-center justify-between gap-4 p-4">
            <div>
              <p className="font-semibold text-ink">Reel 9:16 (1080x1920)</p>
              <p className="text-xs text-ink-2">Always included for Reels, Shorts, and WhatsApp Status.</p>
            </div>
            <input
              type="checkbox"
              checked
              disabled
              readOnly
              className="h-5 w-5 accent-brand"
              aria-label="Reel 9:16 always on"
            />
          </label>
          {OPTION_ROWS.map((row) => (
            <label
              key={row.key}
              className="flex min-h-[60px] cursor-pointer items-center justify-between gap-4 p-4 hover:bg-bg/60"
            >
              <div>
                <div className="flex items-center gap-2">
                  <p className="font-semibold text-ink">{row.label}</p>
                  {row.studioRecommended ? <Badge tone="accent">Studio</Badge> : null}
                </div>
                <p className="text-xs text-ink-2">{row.helper}</p>
              </div>
              <input
                type="checkbox"
                checked={Boolean(options[row.key])}
                onChange={() => toggleOption(row.key)}
                className="h-5 w-5 accent-brand"
              />
            </label>
          ))}
        </section>

        {error ? (
          <p className="mt-4 rounded-xl border border-danger/30 bg-surface p-3 text-sm text-danger" role="alert">
            {error}
          </p>
        ) : null}

        <div className="mt-6 flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
          <p className="text-sm text-ink-2">{REASSURANCE}</p>
          <Button
            variant="primary"
            size="lg"
            loading={submitting}
            disabled={Boolean(policy?.blocks_export)}
            onClick={handleGenerate}
          >
            Generate ({selectedCount} {selectedCount === 1 ? "file" : "files"})
          </Button>
        </div>
      </Container>
    </main>
  );
}
