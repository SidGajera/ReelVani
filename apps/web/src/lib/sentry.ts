// Optional Sentry client error hook for apps/web (gated strictly by NEXT_PUBLIC_SENTRY_DSN).
export function isSentryEnabled(): boolean {
  return Boolean(process.env.NEXT_PUBLIC_SENTRY_DSN?.trim());
}

export function reportWebError(err: unknown, context?: Record<string, string>): void {
  if (!isSentryEnabled()) return;
  if (typeof window !== "undefined") {
    console.error("[reelvani-sentry-stub]", err, context);
  }
}
