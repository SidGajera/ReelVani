// Public marketing website messages (English first; structured so gu, hi, mr can be added cleanly).
// Honesty rules: zero fake testimonials, zero invented user counts, zero fake customer logos, zero em dashes.

export interface MarketingFaqItem {
  question: string;
  answer: string;
}

export interface MarketingToolItem {
  name: string;
  summary: string;
  tag: string;
}

export interface MarketingMessages {
  brand: {
    name: string;
    maker: string;
    tagline: string;
    reassurance: string;
  };
  nav: {
    howItWorks: string;
    pricing: string;
    contact: string;
    skipToContent: string;
  };
  footer: {
    privacy: string;
    terms: string;
    refundPolicy: string;
    contact: string;
    deleteAccount: string;
    copyright: string;
  };
  meta: {
    homeTitle: string;
    homeDescription: string;
    pricingTitle: string;
    pricingDescription: string;
    howTitle: string;
    howDescription: string;
    privacyTitle: string;
    privacyDescription: string;
    termsTitle: string;
    termsDescription: string;
    refundTitle: string;
    refundDescription: string;
    contactTitle: string;
    contactDescription: string;
    deleteTitle: string;
    deleteDescription: string;
    thanksTitle: string;
    thanksDescription: string;
    notFoundTitle: string;
    notFoundDescription: string;
  };
  hero: {
    eyebrow: string;
    headline: string;
    subheadline: string;
    primaryCta: string;
    playStoreBadge: string;
    stageBadge: string;
    stageLabel: string;
    stageNote: string;
  };
  problem: {
    title: string;
    lead: string;
    points: Array<{ title: string; body: string }>;
  };
  howItWorks: {
    title: string;
    lead: string;
    steps: Array<{ step: string; title: string; body: string }>;
  };
  tools: {
    title: string;
    lead: string;
    items: MarketingToolItem[];
  };
  personalization: {
    badge: string;
    title: string;
    body: string;
    previewLabel: string;
    previewNote: string;
    chips: string[];
  };
  policyShield: {
    badge: string;
    title: string;
    body: string;
    checks: Array<{ title: string; body: string }>;
  };
  pricing: {
    title: string;
    lead: string;
    pilotNote: string;
    freeName: string;
    studioName: string;
    videosPerMonth: string;
    unlimitedVideos: string;
    watermarkFree: string;
    watermarked: string;
    cta: string;
    pricePlaceholder: string;
    billingOffNote: string;
    liveSourceNote: string;
  };
  faq: {
    title: string;
    items: MarketingFaqItem[];
  };
  waitlist: {
    title: string;
    lead: string;
    contactLabel: string;
    contactPlaceholder: string;
    businessLabel: string;
    businessPlaceholder: string;
    consentLabel: string;
    submitLabel: string;
    submittingLabel: string;
    alreadyJoined: string;
    errorInvalid: string;
    errorConsent: string;
    errorGeneric: string;
    noOtpNote: string;
  };
  thanks: {
    title: string;
    body: string;
    backHome: string;
    seeHow: string;
  };
  consent: {
    title: string;
    body: string;
    accept: string;
    reject: string;
  };
  legal: {
    draftBanner: string;
  };
  deleteAccount: {
    title: string;
    lead: string;
    steps: string[];
    whatGetsDeleted: string;
    graceNote: string;
    emailFallback: string;
  };
  notFound: {
    title: string;
    body: string;
    backHome: string;
  };
}

export const marketingEn: MarketingMessages = {
  brand: {
    name: "ReelVani",
    maker: "Gajera Innovations",
    tagline: "Short-form video editing for local businesses",
    reassurance: "Nothing posts without your approval. Easy undo anytime.",
  },
  nav: {
    howItWorks: "How it works",
    pricing: "Pricing",
    contact: "Contact",
    skipToContent: "Skip to main content",
  },
  footer: {
    privacy: "Privacy Policy",
    terms: "Terms of Use",
    refundPolicy: "Refund Policy",
    contact: "Contact",
    deleteAccount: "Delete Account",
    copyright: "ReelVani by Gajera Innovations.",
  },
  meta: {
    homeTitle: "ReelVani: Simple Video Editing for Local Businesses",
    homeDescription:
      "Turn raw phone clips into clean 9:16 business reels with regional captions, safe-zone framing, and Policy Shield checks before export.",
    pricingTitle: "Pricing | ReelVani",
    pricingDescription:
      "Simple monthly plans for local businesses, read directly from the ReelVani plan catalog.",
    howTitle: "How ReelVani Works | 3 Steps & 7 Edit Tools",
    howDescription:
      "See how ReelVani turns your own recorded clips into ready-to-share vertical reels without generating fake faces or voices.",
    privacyTitle: "Privacy Policy (Draft) | ReelVani",
    privacyDescription:
      "Draft privacy policy describing how ReelVani handles OTP login, private media storage, AI transcript redaction, and account deletion.",
    termsTitle: "Terms of Use (Draft) | ReelVani",
    termsDescription:
      "Draft terms of use for ReelVani short-form video editing software by Gajera Innovations.",
    refundTitle: "Refund Policy (Draft) | ReelVani",
    refundDescription:
      "Draft subscription billing, cancellation, and refund policy for ReelVani.",
    contactTitle: "Contact | ReelVani",
    contactDescription:
      "Contact details and support information for ReelVani by Gajera Innovations.",
    deleteTitle: "Delete Your Account | ReelVani",
    deleteDescription:
      "Public instructions for deleting your ReelVani account and stored media, including in-app OTP deletion and grace period details.",
    thanksTitle: "You Are on the Waitlist | ReelVani",
    thanksDescription: "Confirmation for joining the ReelVani early-access waitlist.",
    notFoundTitle: "Page Not Found | ReelVani",
    notFoundDescription: "The requested page could not be found.",
  },
  hero: {
    eyebrow: "Made for local shops and home brands",
    headline: "Record on your phone. Export a clean business reel.",
    subheadline:
      "ReelVani edits only the video you record: trimming pauses, adding Gujarati, Hindi, Marathi, or English captions, and checking claims before export.",
    primaryCta: "Join the waitlist",
    playStoreBadge: "Available on Google Play",
    stageBadge: "9:16 Preview Stage",
    stageLabel: "Tailored for your business",
    stageNote: "Illustrative interface layout (no fake metrics or AI faces).",
  },
  problem: {
    title: "Why posting consistent reels feels hard",
    lead: "Most local business owners already shoot useful clips on their phone. Editing them cleanly is where the week stalls.",
    points: [
      {
        title: "Silence and retakes eat up time",
        body: "Trimming pauses, stumbles, and shaky intros inside complex timelines takes longer than recording the clip.",
      },
      {
        title: "Captions miss regional languages",
        body: "Readable Gujarati, Hindi, and Marathi subtitles need clean fonts, good contrast, and accurate timing.",
      },
      {
        title: "One risky claim or unlicensed song ruins a post",
        body: "Accidentally promising guaranteed cures or using unlicensed music can hurt trust or get a reel muted.",
      },
    ],
  },
  howItWorks: {
    title: "How it works in 3 steps",
    lead: "Non-destructive editing keeps your original clip safe while you review every change.",
    steps: [
      {
        step: "01",
        title: "Set up your business once",
        body: "Add your business name, logo, default language (Gujarati, Hindi, Marathi, or English), tone, and brand rules.",
      },
      {
        step: "02",
        title: "Import or record a clip",
        body: "Upload straight to private object storage or record with the 9:16 safe-zone guide. Your face and voice stay yours.",
      },
      {
        step: "03",
        title: "Review, polish, and export",
        body: "Apply suggested cuts, edit captions, pass Policy Shield, and render when you tap Generate. Easy undo anytime.",
      },
    ],
  },
  tools: {
    title: "The 7 edit tools",
    lead: "Every tool updates an editable timeline JSON (non-destructive). Render runs only when you approve.",
    items: [
      {
        name: "Dead-air cut",
        summary: "Detects long silences and filler gaps so your reel starts and stays brisk.",
        tag: "Pacing",
      },
      {
        name: "Jump cuts",
        summary: "Suggests clean sentence-boundary cuts without changing your meaning.",
        tag: "Flow",
      },
      {
        name: "Punch-in zoom",
        summary: "Flags emphasis moments for gentle reframing keyframes.",
        tag: "Framing",
      },
      {
        name: "Regional captions",
        summary: "Editable subtitles in Gujarati, Hindi, Marathi, or English, plus SRT export.",
        tag: "Captions",
      },
      {
        name: "Audio polish & music",
        summary: "Voice clarity or warm EQ, ducked licensed library music, normalized to -14 LUFS.",
        tag: "Audio",
      },
      {
        name: "Hook check",
        summary: "Scores the first 3 seconds with a plain-language tip to sharpen your opening.",
        tag: "Opening",
      },
      {
        name: "Typed edit instruction",
        summary: "Type a short note like 'cut the pauses' and preview the suggested edits before applying.",
        tag: "Assisted",
      },
    ],
  },
  personalization: {
    badge: "Personalization",
    title: "Tailored for your business",
    body: "Your brand memory stores tone, caption style, brand tint (contrast-checked from your logo), and rules like 'Never blame customers'. Each business workspace keeps its own projects, media, and settings.",
    previewLabel: "Tailored for [Your Business]",
    previewNote: "This label appears inside preview frames only. It is never burned into exported MP4 files.",
    chips: ["Gujarati / Hindi / Marathi / English", "WCAG contrast-checked tint", "Locked brand rules", "Multi-business workspaces"],
  },
  policyShield: {
    badge: "Policy Shield",
    title: "Check before you export",
    body: "A plain-language pre-export check highlights issues you can fix and re-check before rendering.",
    checks: [
      {
        title: "Licensed music verification",
        body: "Confirms background music comes from the licensed catalog or warns on unknown tracks.",
      },
      {
        title: "Risky claim screening",
        body: "Flags health cure claims, guaranteed results, and unproven '100% organic' phrasing in English, Hindi, and Gujarati.",
      },
      {
        title: "Customer-blame check",
        body: "Spots harsh wording that talks down to customers so your brand stays respectful.",
      },
      {
        title: "Zero-AI Face Lock",
        body: "Never generates synthetic faces or clones voices. Any optional narration TTS requires explicit opt-in and is clearly labeled.",
      },
    ],
  },
  pricing: {
    title: "Simple pricing",
    lead: "Loaded directly from the ReelVani plan catalog so this page never drifts from the app.",
    pilotNote: "During early access, billing is switched off while we onboard pilot shops.",
    freeName: "Free",
    studioName: "Studio",
    videosPerMonth: "videos per month",
    unlimitedVideos: "Unlimited videos",
    watermarkFree: "Watermark-free 1080x1920 export",
    watermarked: "Includes ReelVani mark on export",
    cta: "Join the waitlist",
    pricePlaceholder: "Launch pricing shared before paid billing opens",
    billingOffNote: "Pilot mode: billing is currently turned off.",
    liveSourceNote: "Plan limits synced from GET /v1/plans.",
  },
  faq: {
    title: "Frequently asked questions",
    items: [
      {
        question: "Does ReelVani generate fake AI faces or clone my voice?",
        answer:
          "No. Zero-AI Face Lock means ReelVani only edits the video and audio you record yourself. Optional narration text-to-speech is only used if you turn it on and label it.",
      },
      {
        question: "Does ReelVani post directly to Instagram or WhatsApp?",
        answer:
          "No. Nothing posts without your approval. You download your finished MP4 or open the share sheet on your phone to post when you are ready.",
      },
      {
        question: "Which languages are supported?",
        answer:
          "The app supports captions and business defaults in Gujarati, Hindi, Marathi, and English.",
      },
      {
        question: "Does 'Tailored for [Business]' appear in exported videos?",
        answer:
          "No. That indicator is shown only inside the preview stage while editing. Exported MP4 files never include it.",
      },
      {
        question: "How do I delete my account and uploaded videos?",
        answer:
          "You can delete your account inside the app with OTP re-confirmation, or follow the instructions on our /delete-account page. All stored files and profile rows are purged after the grace period.",
      },
    ],
  },
  waitlist: {
    title: "Join the waitlist",
    lead: "Leave your mobile number or email for one launch notice when ReelVani opens on Google Play. No spam and no OTP required here.",
    contactLabel: "Mobile number or email",
    contactPlaceholder: "9876543210 or you@business.com",
    businessLabel: "Business name (optional)",
    businessPlaceholder: "Your shop or brand name",
    consentLabel: "I agree to receive a launch message from ReelVani (Gajera Innovations) about early access. I can opt out anytime.",
    submitLabel: "Join the waitlist",
    submittingLabel: "Joining...",
    alreadyJoined: "You are already on the waitlist. We will message you when ReelVani opens.",
    errorInvalid: "Enter a valid email address or 10 to 15 digit mobile number.",
    errorConsent: "Please tick the consent box before joining.",
    errorGeneric: "Could not join right now. Please try again in a moment.",
    noOtpNote: "No password or OTP needed to join the waitlist.",
  },
  thanks: {
    title: "You are on the waitlist",
    body: "Thank you for your interest in ReelVani. We will send a single note when early access opens.",
    backHome: "Back to home",
    seeHow: "See how it works",
  },
  consent: {
    title: "Optional measurement cookies",
    body: "We always use cookie-free first-party counts for basic page views. Optional Meta Pixel measurement loads only if you accept.",
    accept: "Accept",
    reject: "Reject",
  },
  legal: {
    draftBanner: "REVIEW BY LAWYER: Draft policy prepared from current Phase 1 product behavior. Final legal review is required before public paid launch.",
  },
  deleteAccount: {
    title: "Delete your ReelVani account",
    lead: "You can permanently delete your ReelVani account and associated media at any time.",
    steps: [
      "Open ReelVani and go to Account settings -> Delete account (calls DELETE /v1/me).",
      "Request and enter the 6-digit OTP sent to your verified phone number to confirm deletion.",
      "Your active sessions are revoked immediately and your account enters the scheduled deletion grace period.",
      "After the grace period, our background purge removes your profile row, projects, and all private files from object storage.",
    ],
    whatGetsDeleted:
      "Deleted data includes your user profile, sessions, push tokens, business workspaces you own, brand memory, projects, source clips, and exported videos. Anonymized security audit logs and legally required tax invoices (if paid billing was used) may be retained as required by law.",
    graceNote: "Changed your mind during the grace period? Contact us immediately before permanent purge completes.",
    emailFallback: "Cannot access your phone? Email our privacy contact listed on the Contact page from your registered email address with the subject 'Account deletion request'.",
  },
  notFound: {
    title: "Page not found",
    body: "We could not find that page. Use the links below to head back to ReelVani.",
    backHome: "Back to home",
  },
};
