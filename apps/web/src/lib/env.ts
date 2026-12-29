// The ONLY file that reads process.env (PROMPT rule 1.4). Validated at build and boot.
import { z } from "zod";

const isProd = process.env.NODE_ENV === "production";
const httpsInProd = (v: string) =>
  !isProd || (v.startsWith("https://") && !/localhost|127\.0\.0\.1/.test(v));

const schema = z.object({
  NEXT_PUBLIC_SITE_URL: z.string().url().refine(httpsInProd, "must be https and not localhost in production"),
  NEXT_PUBLIC_API_URL: z.string().url().refine(httpsInProd, "must be https and not localhost in production"),
  NEXT_PUBLIC_MEDIA_BASE_URL: z.string().url().refine(httpsInProd, "must be https and not localhost in production"),
  NEXT_PUBLIC_SENTRY_DSN: z.string().optional(),
  NEXT_PUBLIC_POSTHOG_KEY: z.string().optional(),
  API_INTERNAL_URL: z.string().url(), // server only
});

const parsed = schema.safeParse(process.env);
if (!parsed.success) {
  throw new Error("Invalid environment: " + JSON.stringify(parsed.error.flatten().fieldErrors));
}

// No secret may ever be exposed through NEXT_PUBLIC_ (checked again in CI by scripts/check_env_names).
export const env = parsed.data;
