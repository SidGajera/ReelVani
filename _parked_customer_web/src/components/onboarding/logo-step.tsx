"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import {
  ApiError,
  getActiveBusinessId,
  requestLogoUploadContract,
  updateBusiness,
} from "@/lib/api-client";
import { routes } from "@/lib/routes";
import { Badge, Button, Container } from "@/components/ui";
import { ArrowRightIcon, BrandMarkIcon } from "@/components/ui/icons";
import { contrastRatio, ensureWcagAaHex } from "./constants";

async function extractDominantHex(file: File): Promise<string> {
  const bitmap = await createImageBitmap(file);
  try {
    const canvas = document.createElement("canvas");
    canvas.width = 24;
    canvas.height = 24;
    const ctx = canvas.getContext("2d");
    if (!ctx) return "#059669";
    ctx.drawImage(bitmap, 0, 0, 24, 24);
    const data = ctx.getImageData(0, 0, 24, 24).data;
    let rSum = 0;
    let gSum = 0;
    let bSum = 0;
    let count = 0;
    for (let i = 0; i < data.length; i += 4) {
      const a = data[i + 3] ?? 0;
      if (a < 180) continue;
      rSum += data[i] ?? 0;
      gSum += data[i + 1] ?? 0;
      bSum += data[i + 2] ?? 0;
      count += 1;
    }
    if (count === 0) return "#059669";
    const r = Math.round(rSum / count).toString(16).padStart(2, "0");
    const g = Math.round(gSum / count).toString(16).padStart(2, "0");
    const b = Math.round(bSum / count).toString(16).padStart(2, "0");
    return `#${r}${g}${b}`.toUpperCase();
  } finally {
    bitmap.close();
  }
}

export function LogoStep() {
  const router = useRouter();
  const [previewUrl, setPreviewUrl] = useState<string>("");
  const [selectedFile, setSelectedFile] = useState<File | null>(null);
  const [tintHex, setTintHex] = useState<string>("#059669");
  const [statusMessage, setStatusMessage] = useState<string>("");
  const [saving, setSaving] = useState(false);

  async function handleFileChange(e: React.ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0];
    if (!file) return;
    if (!["image/png", "image/jpeg", "image/webp"].includes(file.type)) {
      setStatusMessage("Please pick a PNG, JPEG, or WebP logo file.");
      return;
    }
    if (file.size > 5 * 1024 * 1024) {
      setStatusMessage("Logo file must be 5 MB or smaller.");
      return;
    }
    setStatusMessage("");
    setSelectedFile(file);
    if (previewUrl) URL.revokeObjectURL(previewUrl);
    setPreviewUrl(URL.createObjectURL(file));
    try {
      const dominant = await extractDominantHex(file);
      setTintHex(ensureWcagAaHex(dominant));
    } catch {
      setTintHex("#059669");
    }
  }

  async function handleContinue() {
    const businessId = getActiveBusinessId();
    if (!businessId) {
      router.push(routes.businesses);
      return;
    }
    setSaving(true);
    setStatusMessage("");
    try {
      await updateBusiness(businessId, { brand_tint_hex: tintHex });
      if (selectedFile) {
        try {
          await requestLogoUploadContract(businessId, {
            mime: selectedFile.type as "image/png" | "image/jpeg" | "image/webp",
            bytes: selectedFile.size,
            sha256: "0".repeat(64),
            dominant_hex: tintHex,
          });
        } catch (err) {
          // Expected 501 until Step 5 wires presigned object storage uploads.
          if (err instanceof ApiError && err.status === 501) {
            setStatusMessage("Brand tint saved. Logo upload connects in Step 5.");
            return;
          }
          throw err;
        }
      }
      router.push(routes.businesses);
    } catch (err) {
      setStatusMessage(err instanceof ApiError ? err.user.message : "Could not save brand tint.");
    } finally {
      setSaving(false);
    }
  }

  const ratio = contrastRatio(tintHex).toFixed(1);

  return (
    <main className="min-h-dvh bg-bg py-6 md:py-12">
      <Container size="narrow">
        <header className="flex items-center justify-between">
          <Link href={routes.onboarding.business} className="flex items-center gap-2.5">
            <BrandMarkIcon className="h-8 w-8" />
            <span className="font-heading text-lg font-extrabold text-ink">Your Studio</span>
          </Link>
          <Badge tone="accent">Step 2 of 2</Badge>
        </header>

        <section className="card-surface mt-8 p-6 md:p-8">
          <p className="text-xs font-semibold uppercase tracking-wide text-accent">P1-01b Logo</p>
          <h1 className="mt-2 font-heading text-2xl font-extrabold text-ink md:text-3xl">
            Add your shop logo
          </h1>
          <p className="mt-2 text-sm text-ink-2">
            We auto-pick one accessible brand tint from your logo (contrast checked for WCAG AA).
            Logo file upload connects in Step 5.
          </p>

          <div className="mt-6 grid gap-5 md:grid-cols-12 md:items-center">
            <div className="md:col-span-7">
              <label
                htmlFor="logo-upload"
                className="flex min-h-[140px] cursor-pointer flex-col items-center justify-center rounded-2xl border-2 border-dashed border-border-strong bg-bg px-4 py-6 text-center hover:border-accent"
              >
                {previewUrl ? (
                  // eslint-disable-next-line @next/next/no-img-element
                  <img
                    src={previewUrl}
                    alt="Selected logo preview"
                    width={96}
                    height={96}
                    className="h-24 w-24 rounded-2xl object-contain"
                  />
                ) : (
                  <>
                    <span className="font-heading text-base font-bold text-ink">
                      Choose PNG, JPEG, or WebP
                    </span>
                    <span className="mt-1 text-xs text-ink-3">Max 5 MB</span>
                  </>
                )}
              </label>
              <input
                id="logo-upload"
                type="file"
                accept="image/png,image/jpeg,image/webp"
                onChange={handleFileChange}
                className="sr-only"
              />
            </div>

            <div className="rounded-2xl border border-border bg-bg p-4 md:col-span-5">
              <p className="text-xs font-semibold uppercase tracking-wide text-ink-3">
                Auto-picked tint
              </p>
              <div className="mt-3 flex items-center gap-3">
                <span
                  className="h-11 w-11 shrink-0 rounded-xl border border-border"
                  style={{ backgroundColor: tintHex }}
                  aria-hidden="true"
                />
                <div>
                  <p className="font-heading text-sm font-bold text-ink">{tintHex}</p>
                  <p className="text-xs text-ink-2">Contrast {ratio}:1 (WCAG AA)</p>
                </div>
              </div>
              <p className="mt-3 text-xs text-ink-3">
                Remembered in preview frames only. Nothing posts without your approval.
              </p>
            </div>
          </div>

          {statusMessage ? (
            <p className="mt-4 rounded-xl bg-accent-soft px-4 py-3 text-sm font-medium text-ink">
              {statusMessage}
            </p>
          ) : null}

          <div className="mt-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <Link
              href={routes.businesses}
              className="inline-flex min-h-[44px] items-center justify-center rounded-xl px-4 text-sm font-semibold text-ink-2 hover:text-ink"
            >
              Skip for now
            </Link>
            <Button
              type="button"
              variant="primary"
              size="lg"
              disabled={saving}
              onClick={handleContinue}
              className="w-full sm:w-auto"
            >
              <span>{saving ? "Saving..." : "Save and continue"}</span>
              <ArrowRightIcon className="h-5 w-5" />
            </Button>
          </div>
        </section>
      </Container>
    </main>
  );
}
