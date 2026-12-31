"use client";

import { useRouter } from "next/navigation";
import { useState, type FormEvent } from "react";
import { getMarketingMessages } from "@/i18n/marketing";
import { sendMarketingEvent, submitWaitlist } from "@/lib/api-client";
import { routes } from "@/lib/routes";
import { trackMetaEvent } from "./consent-banner";

export function WaitlistForm({ sourcePath = "/" }: { sourcePath?: string }) {
  const t = getMarketingMessages("en");
  const router = useRouter();
  const [contact, setContact] = useState("");
  const [businessName, setBusinessName] = useState("");
  const [consent, setConsent] = useState(false);
  const [website, setWebsite] = useState(""); // honeypot
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");
  const [info, setInfo] = useState("");

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setError("");
    setInfo("");

    const trimmed = contact.trim();
    if (trimmed.length < 5) {
      setError(t.waitlist.errorInvalid);
      return;
    }
    if (!consent) {
      setError(t.waitlist.errorConsent);
      return;
    }

    setSubmitting(true);
    try {
      const res = await submitWaitlist({
        phone_or_email: trimmed,
        business_name: businessName.trim() || undefined,
        language: "en",
        consent: true,
        consent_text_version: "v1",
        source_path: sourcePath,
        website,
      });
      void sendMarketingEvent({
        event_name: "waitlist_submit",
        path: sourcePath,
        label: res.deduplicated ? "deduplicated" : "joined",
      });
      trackMetaEvent("Lead");
      if (res.deduplicated) {
        setInfo(t.waitlist.alreadyJoined);
        return;
      }
      router.push(routes.waitlistThanks);
    } catch (err) {
      setError(err instanceof Error && err.message ? err.message : t.waitlist.errorGeneric);
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <form
      onSubmit={handleSubmit}
      noValidate
      className="card-surface mx-auto w-full max-w-lg p-6 text-left sm:p-8"
      aria-label={t.waitlist.title}
    >
      <div className="space-y-4">
        <div>
          <label htmlFor="waitlist-contact" className="block text-sm font-semibold text-ink">
            {t.waitlist.contactLabel}
          </label>
          <input
            id="waitlist-contact"
            name="phone_or_email"
            type="text"
            inputMode="email"
            autoComplete="email"
            required
            value={contact}
            onChange={(e) => setContact(e.target.value)}
            placeholder={t.waitlist.contactPlaceholder}
            className="mt-1.5 min-h-[44px] w-full rounded-xl border border-line bg-bg px-3.5 text-base text-ink placeholder:text-ink-3 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
          />
        </div>

        <div>
          <label htmlFor="waitlist-business" className="block text-sm font-semibold text-ink">
            {t.waitlist.businessLabel}
          </label>
          <input
            id="waitlist-business"
            name="business_name"
            type="text"
            autoComplete="organization"
            value={businessName}
            onChange={(e) => setBusinessName(e.target.value)}
            placeholder={t.waitlist.businessPlaceholder}
            className="mt-1.5 min-h-[44px] w-full rounded-xl border border-line bg-bg px-3.5 text-base text-ink placeholder:text-ink-3 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
          />
        </div>

        {/* Honeypot: hidden from real users and screen readers */}
        <div className="hidden" aria-hidden="true">
          <label htmlFor="waitlist-website">Website</label>
          <input
            id="waitlist-website"
            name="website"
            type="text"
            tabIndex={-1}
            autoComplete="off"
            value={website}
            onChange={(e) => setWebsite(e.target.value)}
          />
        </div>

        <label className="flex cursor-pointer items-start gap-3 text-sm text-ink-2">
          <input
            id="waitlist-consent"
            name="consent"
            type="checkbox"
            checked={consent}
            onChange={(e) => setConsent(e.target.checked)}
            className="mt-0.5 h-5 w-5 shrink-0 accent-brand focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
          />
          <span>{t.waitlist.consentLabel}</span>
        </label>

        {error ? (
          <p role="alert" className="rounded-xl bg-danger-soft px-3.5 py-2.5 text-sm font-medium text-danger">
            {error}
          </p>
        ) : null}
        {info ? (
          <p role="status" className="rounded-xl bg-ok-soft px-3.5 py-2.5 text-sm font-medium text-ok">
            {info}
          </p>
        ) : null}

        <button
          type="submit"
          disabled={submitting}
          className="inline-flex min-h-[48px] w-full items-center justify-center rounded-xl bg-brand px-5 text-base font-bold text-surface transition hover:bg-brand-hover focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ink disabled:cursor-not-allowed disabled:opacity-60"
        >
          {submitting ? t.waitlist.submittingLabel : t.waitlist.submitLabel}
        </button>

        <p className="text-center text-xs text-ink-3">{t.waitlist.noOtpNote}</p>
      </div>
    </form>
  );
}
