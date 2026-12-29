// The ONLY place that calls fetch() on the API (PROMPT rule 1.10). A CI check fails on fetch( elsewhere.
import { apiUrl } from "./urls";
import { mapError, type Problem, type UserError } from "./error-map";

export class ApiError extends Error {
  constructor(public user: UserError) { super(user.message); }
}

function csrf(): string {
  if (typeof document === "undefined") return "";
  return document.cookie.split("; ").find((c) => c.startsWith("csrf="))?.split("=")[1] ?? "";
}

import type { BusinessDetailsInput } from "./validation/business";

export type SaveBusinessDetailsResult =
  | {
      connected: false;
      endpoint: string;
      method: "POST";
      payload: BusinessDetailsInput;
    }
  | {
      connected: true;
      publicId: string;
      payload: BusinessDetailsInput;
    };

/**
 * Typed submit helper for P1-01 business details.
 * Step 1 intentionally does not wire this to a live API endpoint yet.
 */
export async function saveBusinessDetails(
  input: BusinessDetailsInput,
): Promise<SaveBusinessDetailsResult> {
  await Promise.resolve();
  return {
    connected: false,
    endpoint: "/api/v1/brand",
    method: "POST",
    payload: input,
  };
}

export async function api<T>(path: string, init: RequestInit = {}): Promise<T> {
  const method = (init.method ?? "GET").toUpperCase();
  const headers = new Headers(init.headers);
  if (init.body && !headers.has("Content-Type")) headers.set("Content-Type", "application/json");
  if (method !== "GET") headers.set("X-CSRF-Token", csrf());
  let res: Response;
  try {
    res = await fetch(apiUrl(path), { ...init, headers, credentials: "include" });
  } catch {
    throw new ApiError(mapError(null, true));
  }
  if (res.ok) return (res.status === 204 ? undefined : await res.json()) as T;
  let problem: Problem | null = null;
  try { problem = (await res.json()) as Problem; } catch { /* non JSON error body */ }
  throw new ApiError(mapError(problem ?? { status: res.status, code: "unknown", request_id: "" }));
}
