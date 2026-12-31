"use client";

import { useEffect, useState } from "react";
import { getMarketingMessages } from "@/i18n/marketing";
import { sendMarketingEvent } from "@/lib/api-client";
import { env } from "@/lib/env";

const CONSENT_KEY = "rv_marketing_consent";

declare global {
  interface Window {
    fbq?: ((...args: unknown[]) => void) & { callMethod?: (...args: unknown[]) => void; queue?: unknown[]; loaded?: boolean; version?: string };
    _fbq?: unknown;
  }
}

export function trackMetaEvent(eventName: "ViewContent" | "Lead"): void {
  if (typeof window === "undefined") return;
  if (!(env.NEXT_PUBLIC_META_PIXEL_ID ?? "").trim()) return;
  if (window.localStorage.getItem(CONSENT_KEY) !== "accepted") return;
  if (typeof window.fbq === "function") {
    window.fbq("track", eventName);
  }
}

function loadMetaPixel(pixelId: string): void {
  if (typeof window === "undefined" || !pixelId) return;
  if (document.getElementById("rv-meta-pixel")) return;

  const fbqFn = function (...args: unknown[]) {
    if (fbqFn.callMethod) {
      fbqFn.callMethod(...args);
    } else {
      fbqFn.queue = fbqFn.queue ?? [];
      fbqFn.queue.push(args);
    }
  } as NonNullable<Window["fbq"]>;
  fbqFn.queue = [];
  fbqFn.loaded = true;
  fbqFn.version = "2.0";
  window.fbq = fbqFn;
  window._fbq = fbqFn;

  const script = document.createElement("script");
  script.id = "rv-meta-pixel";
  script.async = true;
  script.src = "https://connect.facebook.net/en_US/fbevents.js";
  document.head.appendChild(script);

  window.fbq("init", pixelId);
  window.fbq("track", "ViewContent");
}

export function MarketingConsentAndTelemetry() {
  const t = getMarketingMessages("en");
  const pixelId = (env.NEXT_PUBLIC_META_PIXEL_ID ?? "").trim();
  const [decision, setDecision] = useState<"loading" | "unknown" | "accepted" | "rejected">("loading");

  useEffect(() => {
    const path = window.location.pathname || "/";
    let referrerHost: string | undefined;
    try {
      if (document.referrer) {
        referrerHost = new URL(document.referrer).hostname;
      }
    } catch {
      referrerHost = undefined;
    }
    void sendMarketingEvent({
      event_name: "page_view",
      path,
      referrer_host: referrerHost,
    });

    const timer = window.setTimeout(() => {
      try {
        const saved = window.localStorage.getItem(CONSENT_KEY);
        if (saved === "accepted") {
          setDecision("accepted");
          if (pixelId) loadMetaPixel(pixelId);
        } else if (saved === "rejected") {
          setDecision("rejected");
        } else {
          setDecision("unknown");
        }
      } catch {
        setDecision("unknown");
      }
    }, 0);
    return () => window.clearTimeout(timer);
  }, [pixelId]);

  const handleChoice = (choice: "accepted" | "rejected") => {
    try {
      window.localStorage.setItem(CONSENT_KEY, choice);
    } catch {
      // Ignore storage errors in private browsing.
    }
    setDecision(choice);
    if (choice === "accepted" && pixelId) {
      loadMetaPixel(pixelId);
    }
  };

  if (decision !== "unknown") return null;

  return (
    <aside
      role="dialog"
      aria-label={t.consent.title}
      data-testid="consent-banner"
      className="fixed inset-x-3 bottom-3 z-50 mx-auto max-w-2xl rounded-2xl border border-line bg-surface p-4 shadow-lg sm:inset-x-6 sm:bottom-5 sm:p-5"
    >
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div className="max-w-md">
          <p className="font-heading text-sm font-bold text-ink">{t.consent.title}</p>
          <p className="mt-1 text-xs leading-relaxed text-ink-2">{t.consent.body}</p>
        </div>
        {/* Equal prominence for Accept and Reject */}
        <div className="flex shrink-0 items-center gap-2">
          <button
            type="button"
            onClick={() => handleChoice("rejected")}
            className="min-h-[44px] flex-1 rounded-xl border border-ink bg-surface px-5 text-sm font-semibold text-ink hover:bg-bg focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand sm:flex-none"
          >
            {t.consent.reject}
          </button>
          <button
            type="button"
            onClick={() => handleChoice("accepted")}
            className="min-h-[44px] flex-1 rounded-xl border border-ink bg-ink px-5 text-sm font-semibold text-surface hover:opacity-90 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand sm:flex-none"
          >
            {t.consent.accept}
          </button>
        </div>
      </div>
    </aside>
  );
}
