"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { adminFetch } from "@/lib/admin-api";

const NAV_ITEMS = [
  { href: "/", label: "Overview" },
  { href: "/ai", label: "AI control" },
  { href: "/ai/usage", label: "AI usage and cost" },
  { href: "/users", label: "Users and businesses" },
  { href: "/subscriptions", label: "Subscriptions" },
  { href: "/tickets", label: "Tickets" },
  { href: "/waitlist", label: "Waitlist" },
  { href: "/jobs", label: "Jobs and queue" },
  { href: "/plans", label: "Plans and quotas" },
  { href: "/policy-rules", label: "Policy rules" },
  { href: "/audit-log", label: "Audit log" },
  { href: "/health", label: "System health" },
  { href: "/settings", label: "Settings" },
];

export function AdminShell({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <div className="flex min-h-dvh">
      <aside className="w-60 shrink-0 border-r border-black/10 bg-white p-4">
        <p className="text-xs font-semibold uppercase tracking-wide text-[#6d28d9]">Reelvani Admin</p>
        <nav className="mt-4 space-y-1">
          {NAV_ITEMS.map((item) => (
            <Link
              key={item.href}
              href={item.href}
              className="block min-h-[44px] rounded-xl px-3 py-2.5 text-sm font-medium text-[#111827] hover:bg-[#f6f6f4]"
            >
              {item.label}
            </Link>
          ))}
        </nav>
      </aside>
      <main className="flex-1 p-6">
        <h1 className="text-2xl font-bold text-[#111827]">{title}</h1>
        <div className="mt-5">{children}</div>
      </main>
    </div>
  );
}

export function LiveBoard({ title, endpoint }: { title: string; endpoint: string }) {
  const [data, setData] = useState<unknown>(null);
  const [error, setError] = useState("");

  useEffect(() => {
    let active = true;
    adminFetch<unknown>(endpoint)
      .then((res) => {
        if (active) setData(res);
      })
      .catch((err: unknown) => {
        if (active) setError(err instanceof Error ? err.message : "Could not load board.");
      });
    return () => {
      active = false;
    };
  }, [endpoint]);

  return (
    <AdminShell title={title}>
      {error ? (
        <p className="rounded-xl border border-red-300 bg-white p-4 text-sm text-red-700" role="alert">
          {error}
        </p>
      ) : data === null ? (
        <p className="text-sm text-black/60">Loading live data...</p>
      ) : (
        <pre className="overflow-auto rounded-2xl border border-black/10 bg-white p-4 text-xs text-[#111827]">
          {JSON.stringify(data, null, 2)}
        </pre>
      )}
    </AdminShell>
  );
}
