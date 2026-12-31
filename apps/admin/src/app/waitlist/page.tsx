"use client";

import { useEffect, useState } from "react";
import { AdminShell } from "@/components/admin-shell";
import { adminFetch } from "@/lib/admin-api";

type WaitlistItem = {
  id: string;
  contact_type: string;
  contact_masked: string;
  business_name: string | null;
  language: string;
  consent_accepted: boolean;
  consent_text_version: string;
  source_path: string | null;
  created_at: string;
};

export default function WaitlistAdminPage() {
  const [items, setItems] = useState<WaitlistItem[] | null>(null);
  const [total, setTotal] = useState(0);
  const [error, setError] = useState("");
  const apiBase = process.env.NEXT_PUBLIC_API_URL ?? "";

  useEffect(() => {
    let active = true;
    adminFetch<{ total: number; items: WaitlistItem[] }>("/admin-api/waitlist?limit=50")
      .then((res) => {
        if (active) {
          setItems(res.items);
          setTotal(res.total);
        }
      })
      .catch((err: unknown) => {
        if (active) setError(err instanceof Error ? err.message : "Could not load waitlist.");
      });
    return () => {
      active = false;
    };
  }, []);

  return (
    <AdminShell title="Waitlist">
      <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
        <p className="text-sm text-black/70">Total signups: {total}</p>
        <a
          href={`${apiBase.replace(/\/$/, "")}/admin-api/waitlist/export.csv`}
          className="inline-flex min-h-[44px] items-center rounded-xl bg-[#f97316] px-4 text-sm font-semibold text-white hover:bg-[#ea580c]"
        >
          Export CSV
        </a>
      </div>
      {error ? (
        <p className="rounded-xl border border-red-300 bg-white p-4 text-sm text-red-700" role="alert">
          {error}
        </p>
      ) : items === null ? (
        <p className="text-sm text-black/60">Loading waitlist entries...</p>
      ) : items.length === 0 ? (
        <p className="rounded-xl border border-black/10 bg-white p-4 text-sm text-black/70">
          No waitlist signups yet.
        </p>
      ) : (
        <div className="overflow-x-auto rounded-2xl border border-black/10 bg-white">
          <table className="w-full text-left text-sm">
            <thead className="border-b border-black/10 bg-[#f6f6f4] text-xs uppercase text-black/70">
              <tr>
                <th className="px-4 py-3">Type</th>
                <th className="px-4 py-3">Contact</th>
                <th className="px-4 py-3">Business</th>
                <th className="px-4 py-3">Lang</th>
                <th className="px-4 py-3">Source</th>
                <th className="px-4 py-3">Joined (UTC)</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-black/10">
              {items.map((row) => (
                <tr key={row.id}>
                  <td className="px-4 py-3 font-medium">{row.contact_type}</td>
                  <td className="px-4 py-3 font-mono text-xs">{row.contact_masked}</td>
                  <td className="px-4 py-3">{row.business_name ?? "-"}</td>
                  <td className="px-4 py-3">{row.language}</td>
                  <td className="px-4 py-3 text-xs">{row.source_path ?? "/"}</td>
                  <td className="px-4 py-3 text-xs">{row.created_at}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </AdminShell>
  );
}
