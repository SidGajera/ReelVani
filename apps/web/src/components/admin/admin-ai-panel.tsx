"use client";

import { useEffect, useState } from "react";
import {
  ApiError,
  fetchAdminAiDashboard,
  setAdminAiKillSwitch,
  testAdminAiProvider,
  toggleAdminAiProvider,
  type AdminDashboardResponse,
} from "@/lib/api-client";
import { Badge, Button, Container, Skeleton } from "@/components/ui";

export function AdminAiPanel() {
  const [data, setData] = useState<AdminDashboardResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  async function load() {
    setLoading(true);
    setError("");
    try {
      const res = await fetchAdminAiDashboard();
      setData(res);
    } catch (err) {
      setError(
        err instanceof ApiError
          ? err.user.message
          : "Admin sign in with 2-step verification required.",
      );
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    let alive = true;
    async function init() {
      try {
        const res = await fetchAdminAiDashboard();
        if (!alive) return;
        setData(res);
      } catch (err) {
        if (!alive) return;
        setError(
          err instanceof ApiError
            ? err.user.message
            : "Admin sign in with 2-step verification required.",
        );
      } finally {
        if (alive) setLoading(false);
      }
    }
    void init();
    return () => {
      alive = false;
    };
  }, []);

  async function handleToggle(provider: "openai" | "gemini" | "claude", nextEnabled: boolean) {
    setMessage("");
    setError("");
    try {
      await toggleAdminAiProvider(provider, nextEnabled);
      setMessage(`Updated ${provider} to ${nextEnabled ? "enabled" : "disabled"}.`);
      await load();
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Could not update provider.");
    }
  }

  async function handleTest(provider: "openai" | "gemini" | "claude") {
    setMessage("");
    setError("");
    try {
      const res = await testAdminAiProvider(provider);
      setMessage(`${provider} test: ${res.ok ? "ok" : res.detail}`);
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Provider test failed.");
    }
  }

  async function handleKillSwitch(nextEnabled: boolean) {
    setMessage("");
    setError("");
    try {
      const res = await setAdminAiKillSwitch(nextEnabled);
      setMessage(
        res.effective_enabled
          ? "Global AI enabled."
          : "Global kill switch active: rule-based fallback will be used.",
      );
      await load();
    } catch (err) {
      setError(err instanceof ApiError ? err.user.message : "Could not update kill switch.");
    }
  }

  return (
    <main className="min-h-dvh bg-bg py-8">
      <Container size="default">
        <header className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wide text-accent">
              Admin only (MFA + CSRF)
            </p>
            <h1 className="mt-1 font-heading text-3xl font-extrabold text-ink">
              AI Gateway controls
            </h1>
          </div>
          {data ? (
            <Button
              variant={data.effective_ai_enabled ? "secondary" : "primary"}
              onClick={() => void handleKillSwitch(!data.effective_ai_enabled)}
            >
              {data.effective_ai_enabled ? "Pause global AI" : "Enable global AI"}
            </Button>
          ) : null}
        </header>

        {data?.cap_alert_80pct ? (
          <div className="mt-5 rounded-2xl border border-danger/30 bg-danger-soft px-4 py-3 text-sm font-semibold text-danger">
            Alert: global AI spend reached 80 percent of the monthly cap.
          </div>
        ) : null}

        {data && (data.warnings?.length ?? 0) > 0 ? (
          <div className="mt-4 rounded-2xl border border-accent/30 bg-accent-soft px-4 py-3 text-sm text-ink">
            <p className="font-semibold">Rule-based fallback warning</p>
            <ul className="mt-1 list-disc pl-5">
              {(data.warnings ?? []).map((w) => (
                <li key={w}>{w}</li>
              ))}
            </ul>
          </div>
        ) : null}

        {message ? (
          <p className="mt-4 rounded-xl bg-ok-soft px-4 py-3 text-sm font-medium text-ink">{message}</p>
        ) : null}
        {error ? (
          <p className="mt-4 rounded-xl bg-danger-soft px-4 py-3 text-sm font-medium text-danger">{error}</p>
        ) : null}

        {loading ? (
          <div className="mt-6 grid gap-4 md:grid-cols-3">
            <Skeleton className="h-36 rounded-2xl" />
            <Skeleton className="h-36 rounded-2xl" />
            <Skeleton className="h-36 rounded-2xl" />
          </div>
        ) : data ? (
          <>
            <section className="mt-6 grid gap-4 md:grid-cols-3">
              {data.providers.map((p) => (
                <article key={p.provider} className="card-surface p-5">
                  <div className="flex items-center justify-between gap-2">
                    <h2 className="font-heading text-xl font-bold capitalize text-ink">
                      {p.provider}
                    </h2>
                    <Badge tone={p.enabled ? "ok" : "neutral"}>
                      {p.enabled ? "Enabled" : "Disabled"}
                    </Badge>
                  </div>
                  <p className="mt-2 text-xs text-ink-2">
                    {p.key_set ? `Key set (ending ${p.key_last4 ?? "****"})` : "Key not set in env"}
                  </p>
                  <div className="mt-4 flex flex-wrap gap-2">
                    <Button
                      variant="secondary"
                      onClick={() => void handleToggle(p.provider, !p.enabled)}
                    >
                      {p.enabled ? "Disable" : "Enable"}
                    </Button>
                    <Button variant="ghost" onClick={() => void handleTest(p.provider)}>
                      Test connection
                    </Button>
                  </div>
                </article>
              ))}
            </section>

            <section className="card-surface mt-6 p-6">
              <h2 className="font-heading text-xl font-bold text-ink">Per-task routing</h2>
              <p className="mt-1 text-sm text-ink-2">
                Customers never pick a provider. They only toggle per-business AI suggestions on or off.
              </p>
              <div className="mt-4 space-y-3">
                {data.routes.length === 0 ? (
                  <p className="text-sm text-ink-3">No custom routes configured yet.</p>
                ) : (
                  data.routes.map((r) => (
                    <div
                      key={r.task}
                      className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-line px-4 py-3"
                    >
                      <div>
                        <p className="font-semibold text-ink">{r.task}</p>
                        <p className="text-xs text-ink-2">
                          Order: {r.provider_order.join(" > ")}
                        </p>
                      </div>
                      <Badge tone={r.warning ? "neutral" : "ok"}>
                        {r.warning ?? "Active"}
                      </Badge>
                    </div>
                  ))
                )}
              </div>
            </section>
          </>
        ) : null}
      </Container>
    </main>
  );
}
