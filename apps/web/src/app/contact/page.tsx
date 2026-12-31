import type { Metadata } from "next";
import { MarketingFooter, MarketingHeader } from "@/components/marketing/site-shell";
import { getMarketingMessages } from "@/i18n/marketing";
import { buildPageMetadata } from "@/lib/seo";

const t = getMarketingMessages("en");

export const metadata: Metadata = buildPageMetadata({
  title: t.meta.contactTitle,
  description: t.meta.contactDescription,
  path: "/contact",
});

export default function ContactPage() {
  return (
    <div className="min-h-dvh bg-bg text-ink">
      <MarketingHeader />
      <main id="main-content" className="mx-auto max-w-3xl px-4 py-12 sm:px-6">
        <h1 className="font-heading text-4xl font-extrabold text-ink">Contact ReelVani</h1>
        <p className="mt-3 text-base text-ink-2">
          ReelVani is built by Gajera Innovations. Reach out for pilot onboarding, privacy requests, or support questions.
        </p>
        <div className="card-surface mt-8 space-y-4 p-6 text-sm text-ink-2">
          <div>
            <p className="font-heading font-bold text-ink">Support & Pilot Access</p>
            <p className="mt-1">In-app: Help and support tickets (with automatic device context, never media).</p>
          </div>
          <div>
            <p className="font-heading font-bold text-ink">Privacy & Grievance Contact</p>
            <p className="mt-1">
              Add verified support email and registered postal address before public Play Store launch.
            </p>
          </div>
        </div>
      </main>
      <MarketingFooter />
    </div>
  );
}
