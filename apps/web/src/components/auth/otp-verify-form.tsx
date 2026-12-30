"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { ApiError, requestOtp, verifyOtp } from "@/lib/api-client";
import { routes } from "@/lib/routes";
import { Badge, Button, Container, Input } from "@/components/ui";
import { ArrowRightIcon, BrandMarkIcon } from "@/components/ui/icons";

export function OtpVerifyForm() {
  const router = useRouter();
  const params = useSearchParams();
  const phone = params.get("phone") ?? "";
  const [code, setCode] = useState("");
  const [cooldown, setCooldown] = useState(30);
  const [error, setError] = useState("");
  const [submitting, setSubmitting] = useState(false);

  useEffect(() => {
    if (cooldown <= 0) return;
    const timer = window.setTimeout(() => setCooldown((v) => v - 1), 1000);
    return () => window.clearTimeout(timer);
  }, [cooldown]);

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!/^\d{6}$/.test(code.trim())) {
      setError("Enter the 6-digit code sent to your mobile.");
      return;
    }
    if (!phone) {
      setError("Missing mobile number. Go back and enter your number again.");
      return;
    }
    setError("");
    setSubmitting(true);
    try {
      const tokens = await verifyOtp({
        phone_e164: phone,
        code: code.trim(),
        device: "web",
      });
      router.push(tokens.is_new_user ? routes.onboarding.business : routes.businesses);
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Could not verify the code right now.");
    } finally {
      setSubmitting(false);
    }
  }

  async function handleResend() {
    if (!phone || cooldown > 0) return;
    setError("");
    try {
      const out = await requestOtp({ phone_e164: phone });
      setCooldown(out.resend_after_seconds);
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Could not resend the code.");
    }
  }

  return (
    <main className="min-h-dvh bg-bg py-6 md:py-14">
      <Container size="narrow">
        <header className="flex items-center justify-between">
          <Link href={routes.signIn} className="flex items-center gap-2.5">
            <BrandMarkIcon className="h-8 w-8" />
            <span className="font-heading text-lg font-extrabold text-ink">Reelvani</span>
          </Link>
          <Badge tone="accent">P1-00b</Badge>
        </header>

        <section className="card-surface mt-8 p-6 md:p-8">
          <p className="text-xs font-semibold uppercase tracking-wide text-accent">Enter code</p>
          <h1 className="mt-2 font-heading text-2xl font-extrabold text-ink md:text-3xl">
            Enter your 6-digit code
          </h1>
          <p className="mt-2 text-sm text-ink-2">
            Sent to <span className="font-semibold text-ink">{phone || "your mobile number"}</span>.
            The code expires in 5 minutes.
          </p>

          <form onSubmit={handleSubmit} className="mt-6 space-y-5" noValidate>
            <Input
              id="otp_code"
              name="otp_code"
              inputMode="numeric"
              autoComplete="one-time-code"
              maxLength={6}
              label="6-digit code"
              placeholder="123456"
              value={code}
              error={error}
              onChange={(e) => setCode(e.target.value.replaceAll(/\D/g, "").slice(0, 6))}
            />

            <Button
              type="submit"
              variant="primary"
              size="lg"
              disabled={submitting}
              className="w-full"
            >
              <span>{submitting ? "Checking code..." : "Verify and continue"}</span>
              <ArrowRightIcon className="h-5 w-5" />
            </Button>
          </form>

          <div className="mt-5 flex items-center justify-between text-sm">
            <Link href={routes.signIn} className="min-h-[44px] inline-flex items-center font-semibold text-ink-2 hover:text-ink">
              Change number
            </Link>
            <button
              type="button"
              onClick={handleResend}
              disabled={cooldown > 0}
              className="min-h-[44px] inline-flex items-center font-semibold text-accent disabled:text-ink-3"
            >
              {cooldown > 0 ? `Resend in ${cooldown}s` : "Resend code"}
            </button>
          </div>
        </section>
      </Container>
    </main>
  );
}
