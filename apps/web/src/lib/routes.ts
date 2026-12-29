// Typed page routes. Components never write path strings by hand.
export const routes = {
  home: "/",
  pricing: "/#pricing",
  signIn: "/sign-in",
  verify: "/sign-in/verify",
  onboarding: { business: "/start/business", logo: "/start/logo" },
  studio: "/studio",
  upload: "/studio/new",
  editor: (projectId: string) => `/studio/${projectId}/edit`,
  generate: (projectId: string) => `/studio/${projectId}/generate`,
  progress: (jobId: string) => `/studio/jobs/${jobId}`,
  ready: (jobId: string) => `/studio/jobs/${jobId}/ready`,
  gallery: "/studio/clips",
  brand: "/studio/brand",
  privacy: "/privacy",
  terms: "/terms",
  refunds: "/refunds",
} as const;
