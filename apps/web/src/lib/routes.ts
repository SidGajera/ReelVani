// Typed page routes for the public marketing site. Components never write path strings by hand.
export const routes = {
  home: "/",
  pricing: "/pricing",
  howItWorks: "/how-it-works",
  privacy: "/privacy",
  terms: "/terms",
  refundPolicy: "/refund-policy",
  contact: "/contact",
  deleteAccount: "/delete-account",
  waitlistThanks: "/waitlist-thanks",
  // Legacy aliases kept for compatibility with shared components/tests
  refunds: "/refund-policy",
  intro: "/how-it-works",
  signIn: "/#waitlist",
  onboarding: { business: "/#waitlist", logo: "/#waitlist" },
} as const;
