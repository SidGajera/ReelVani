"use client";

import Link from "next/link";
import type { BusinessResponse } from "@/lib/api-client";
import { setActiveBusinessId } from "@/lib/api-client";
import { routes } from "@/lib/routes";

export interface BusinessSwitcherProps {
  businesses: BusinessResponse[];
  activeBusinessId: string;
  onChange: (businessId: string) => void;
}

export function BusinessSwitcher({ businesses, activeBusinessId, onChange }: BusinessSwitcherProps) {
  if (businesses.length === 0) {
    return (
      <Link
        href={routes.businesses}
        className="inline-flex min-h-[44px] items-center rounded-xl border border-border bg-surface px-3 text-sm font-semibold text-ink hover:bg-bg"
      >
        Your businesses
      </Link>
    );
  }

  return (
    <div className="flex items-center gap-2">
      <label htmlFor="business-switcher" className="sr-only">
        Active business
      </label>
      <select
        id="business-switcher"
        value={activeBusinessId}
        onChange={(e) => {
          setActiveBusinessId(e.target.value);
          onChange(e.target.value);
        }}
        className="min-h-[44px] max-w-[200px] rounded-xl border border-border bg-surface px-3 text-sm font-semibold text-ink focus:border-accent focus:outline-none"
      >
        {businesses.map((biz) => (
          <option key={biz.id} value={biz.id}>
            {biz.name}
          </option>
        ))}
      </select>
      <Link
        href={routes.businesses}
        className="hidden min-h-[44px] items-center rounded-xl px-2.5 text-sm font-semibold text-ink-2 hover:text-ink sm:inline-flex"
      >
        Manage
      </Link>
    </div>
  );
}
