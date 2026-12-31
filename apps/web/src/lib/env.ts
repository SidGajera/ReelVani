// The ONLY file that reads process.env (PROMPT rule 1.4). Validated at build and boot.
import { z } from "zod";

const isProd = process.env.NODE_ENV === "production";
const isServer = typeof window === "undefined";
const httpsInProd = (v: string) =>
  !isProd || (v.startsWith("https://") && !/localhost|127\.0\.0\.1/.test(v));

const clientSchema = z.object({
  NEXT_PUBLIC_SITE_URL: z.string().url().refine(httpsInProd, "must be https and not localhost in production"),
  NEXT_PUBLIC_API_URL: z.string().url().refine(httpsInProd, "must be https and not localhost in production"),
  NEXT_PUBLIC_MEDIA_BASE_URL: z.string().url().refine(httpsInProd, "must be https and not localhost in production"),
  NEXT_PUBLIC_SENTRY_DSN: z.string().optional(),
  NEXT_PUBLIC_POSTHOG_KEY: z.string().optional(),
  NEXT_PUBLIC_META_PIXEL_ID: z.string().optional(),
  NEXT_PUBLIC_PLAY_STORE_URL: z.string().url().optional().or(z.literal("")),
});

const serverSchema = clientSchema.extend({
  API_INTERNAL_URL: z.string().url(), // server only
});

// Literal property reads so Next.js inlines public vars in browser bundles.
const rawClientEnv = {
  NEXT_PUBLIC_SITE_URL: process.env.NEXT_PUBLIC_SITE_URL,
  NEXT_PUBLIC_API_URL: process.env.NEXT_PUBLIC_API_URL,
  NEXT_PUBLIC_MEDIA_BASE_URL: process.env.NEXT_PUBLIC_MEDIA_BASE_URL,
  NEXT_PUBLIC_SENTRY_DSN: process.env.NEXT_PUBLIC_SENTRY_DSN,
  NEXT_PUBLIC_POSTHOG_KEY: process.env.NEXT_PUBLIC_POSTHOG_KEY,
  NEXT_PUBLIC_META_PIXEL_ID: process.env.NEXT_PUBLIC_META_PIXEL_ID,
  NEXT_PUBLIC_PLAY_STORE_URL: process.env.NEXT_PUBLIC_PLAY_STORE_URL,
};

const parsed = isServer
  ? serverSchema.safeParse({
      ...rawClientEnv,
      API_INTERNAL_URL: process.env.API_INTERNAL_URL,
    })
  : clientSchema.safeParse(rawClientEnv);

if (!parsed.success) {
  throw new Error("Invalid environment: " + JSON.stringify(parsed.error.flatten().fieldErrors));
}

// No secret may ever be exposed through NEXT_PUBLIC_ (checked again in CI by scripts/check_env_names).
export const env = parsed.data as z.infer<typeof serverSchema>;
