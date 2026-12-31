// Dedicated API client for the separate ReelVani Admin app (admin.<domain>).
// Sends cookie session + X-CSRF-Token on every write. Never stores AI keys.

const ADMIN_API_BASE = (process.env.NEXT_PUBLIC_ADMIN_API_URL ?? "/admin-api").replace(/\/+$/, "");

function readCsrfCookie(): string {
  if (typeof document === "undefined") return "";
  const match = document.cookie.match(/(?:^|;\s*)rv_admin_csrf=([^;]+)/);
  return match ? decodeURIComponent(match[1]) : "";
}

export async function adminFetch<T>(path: string, init: RequestInit = {}): Promise<T> {
  const method = (init.method ?? "GET").toUpperCase();
  const headers = new Headers(init.headers);
  if (init.body && !headers.has("Content-Type")) {
    headers.set("Content-Type", "application/json");
  }
  if (method !== "GET" && method !== "HEAD") {
    const csrf = readCsrfCookie();
    if (csrf) headers.set("X-CSRF-Token", csrf);
  }
  const res = await fetch(`${ADMIN_API_BASE}${path}`, {
    ...init,
    headers,
    credentials: "include",
    cache: "no-store",
  });
  if (!res.ok) {
    const text = await res.text();
    let msg = `Request failed (${res.status})`;
    try {
      const parsed = JSON.parse(text) as { message?: string; detail?: string };
      msg = parsed.message ?? parsed.detail ?? msg;
    } catch {
      // Keep status message.
    }
    throw new Error(msg);
  }
  if (res.status === 204) return undefined as T;
  return (await res.json()) as T;
}
