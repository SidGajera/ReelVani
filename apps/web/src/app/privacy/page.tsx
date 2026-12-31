import type { Metadata } from "next";
import { LegalDraftBanner, MarketingFooter, MarketingHeader } from "@/components/marketing/site-shell";
import { getMarketingMessages } from "@/i18n/marketing";
import { buildPageMetadata } from "@/lib/seo";

const t = getMarketingMessages("en");

export const metadata: Metadata = buildPageMetadata({
  title: t.meta.privacyTitle,
  description: t.meta.privacyDescription,
  path: "/privacy",
});

export default function PrivacyPage() {
  return (
    <div className="min-h-dvh bg-bg text-ink">
      <MarketingHeader />
      <main id="main-content" className="mx-auto max-w-3xl px-4 py-12 sm:px-6">
        <LegalDraftBanner />
        <h1 className="font-heading text-4xl font-extrabold text-ink">Privacy Policy (Draft)</h1>
        <div className="mt-6 space-y-6 text-sm leading-relaxed text-ink-2">
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">1. Data we collect</h2>
            <p className="mt-2">
              Waitlist: your phone number or email, optional business name, chosen language, and plain-words consent timestamp.
              App accounts: verified phone number (OTP login), optional personal profile (first name, last name, email),
              business workspaces (name, address, logo, mobile, description), brand memory, projects (non-destructive EDL JSON),
              and private video/image files stored in S3-compatible object storage.
            </p>
          </section>
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">2. How videos and AI work</h2>
            <p className="mt-2">
              Customer media is private and keyed by business workspace. Signed download URLs expire within 15 minutes.
              ReelVani enforces Zero-AI Face Lock: we never generate fake faces or clone voices. Text-based AI suggestions receive
              only redacted transcript text (phone numbers and emails stripped), never raw video or audio files.
            </p>
          </section>
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">3. Analytics and consent</h2>
            <p className="mt-2">
              This marketing site uses cookie-free first-party counts for basic page views, CTA clicks, and waitlist submits.
              Optional Meta Pixel measurement loads only after you tap Accept on the consent banner and only when configured.
            </p>
          </section>
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">4. Your rights (DPDP Act)</h2>
            <p className="mt-2">
              You may export your personal data (GET /v1/me/export), export a business workspace ZIP (POST /v1/businesses/id/export),
              or permanently delete your account and stored media (DELETE /v1/me or /delete-account).
            </p>
          </section>
          <section>
            <h2 className="font-heading text-lg font-bold text-ink">5. Grievance contact</h2>
            <p className="mt-2">
              Gajera Innovations, India. Add final legal entity address and Grievance Officer email before public launch.
            </p>
          </section>
        </div>
      </main>
      <MarketingFooter />
    </div>
  );
}
