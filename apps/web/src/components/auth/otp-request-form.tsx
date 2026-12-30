"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { ApiError, requestOtp } from "@/lib/api-client";
import { routes } from "@/lib/routes";
import { Badge, Button, Container, Input } from "@/components/ui";
import { ArrowRightIcon, BrandMarkIcon } from "@/components/ui/icons";

export function OtpRequestForm() {
  const router = useRouter();
  const [phone, setPhone] = useState("+91");
  const [error, setError] = useState("");
  const [submitting, setSubmitting] = useState(false);

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const cleaned = phone.trim().replaceAll(" ", "").replaceAll("-", "");
    if (!/^\+\d{8,15}$/.test(cleaned)) {
      setError("Enter a valid mobile number with country code, like +919876543210.");
      return;
    }
    setError("");
    setSubmitting(true);
    try {
      await requestOtp({ phone_e164: cleaned });
      router.push(`${routes.verify}?phone=${encodeURIComponent(cleaned)}`);
    } catch (err) {
      if (err instanceof ApiError) {
        setError(err.user.message);
      } else {
        setError("Could not send the code right now. Please try again.");
      }
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <main className="min-h-dvh bg-bg py-6 md:py-14">
      <Container size="narrow">
        <header className="flex items-center justify-between">
          <Link href={routes.intro} className="flex items-center gap-2.5">
            <BrandMarkIcon className="h-8 w-8" />
            <span className="font-heading text-lg font-extrabold text-ink">Reelvani</span>
          </Link>
          <Badge tone="accent">P1-00</Badge>
        </header>

        <section className="card-surface mt-8 p-6 md:p-8">
          <p className="text-xs font-semibold uppercase tracking-wide text-accent">Your Studio</p>
          <h1 className="mt-2 font-heading text-2xl font-extrabold text-ink md:text-3xl">
            Create your studio
          </h1>
          <p className="mt-2 text-sm text-ink-2 md:text-base">
            Sign in with your mobile number. No password needed. We send a 6-digit code.
          </p>

          <form onSubmit={handleSubmit} className="mt-6 space-y-5" noValidate>
            <Input
              id="phone_e164"
              name="phone_e164"
              type="tel"
              inputMode="tel"
              autoComplete="tel"
              label="Mobile number"
              placeholder="+919876543210"
              helperText="Include country code (+91 for India)."
              value={phone}
              error={error}
              onChange={(e) => setPhone(e.target.value)}
            />

            <Button
              type="submit"
              variant="primary"
              size="lg"
              disabled={submitting}
              className="w-full"
            >
              <span>{submitting ? "Sending code..." : "Send verification code"}</span>
              <ArrowRightIcon className="h-5 w-5" />
            </Button>
          </form>

          <p className="mt-6 text-xs text-ink-3">
            Nothing posts without your approval. Easy undo anytime.
          </p>
        </section>
      </Container>
    </main>
  );
}
