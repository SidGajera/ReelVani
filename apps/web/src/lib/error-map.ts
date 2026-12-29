// Maps API problem details (RFC 9457) to plain sentences. Raw bodies are NEVER shown to users.
export type Problem = {
  status: number; code: string; request_id: string; detail?: string;
  errors?: { field: string; message: string }[]; retry_after_seconds?: number;
};

export type UserError = { message: string; fields: Record<string, string>; retryable: boolean; requestId?: string };

export function mapError(p: Problem | null, networkFailed = false): UserError {
  if (networkFailed || !p) return { message: "We could not reach Reelvani. Check your internet and try again.", fields: {}, retryable: true };
  if (p.status === 422) {
    const fields: Record<string, string> = {};
    p.errors?.forEach((e) => (fields[e.field] = e.message));
    return { message: "Please check the highlighted fields.", fields, retryable: false };
  }
  if (p.status === 429) {
    const wait = p.retry_after_seconds ? ` Try again in ${p.retry_after_seconds} seconds.` : "";
    return { message: "That was a lot of tries." + wait, fields: {}, retryable: true };
  }
  if (p.status === 401) return { message: "Please sign in to continue.", fields: {}, retryable: false };
  if (p.status === 403) return { message: "You do not have access to that.", fields: {}, retryable: false };
  if (p.status === 404) return { message: "We could not find that.", fields: {}, retryable: false };
  if (p.status >= 500) return { message: "Something went wrong on our side. Your files are safe. Try again.", fields: {}, retryable: true, requestId: p.request_id };
  return { message: p.detail || "Something did not work. Please try again.", fields: {}, retryable: false };
}
