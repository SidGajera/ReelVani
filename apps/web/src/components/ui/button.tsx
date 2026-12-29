"use client";

import { forwardRef, type ButtonHTMLAttributes } from "react";
import { cn } from "@/lib/cn";
import { SpinnerIcon } from "./icons";

export type ButtonVariant = "primary" | "secondary" | "ghost";
export type ButtonSize = "md" | "lg";

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant;
  size?: ButtonSize;
  loading?: boolean;
  fullWidth?: boolean;
}

const variantClasses: Record<ButtonVariant, string> = {
  primary:
    "bg-brand text-ink font-heading font-bold shadow-[0_6px_18px_rgba(249,115,22,0.22)] hover:bg-brand-hover active:scale-[0.99] focus-visible:outline-ink",
  secondary:
    "bg-surface text-ink border border-line font-semibold hover:bg-bg active:scale-[0.99] focus-visible:outline-accent",
  ghost:
    "bg-transparent text-ink-2 font-medium hover:bg-line/50 hover:text-ink focus-visible:outline-accent",
};

const sizeClasses: Record<ButtonSize, string> = {
  md: "min-h-[44px] px-4 py-2.5 text-base rounded-2xl",
  lg: "min-h-[52px] px-6 py-3.5 text-base rounded-2xl",
};

export const Button = forwardRef<HTMLButtonElement, ButtonProps>(function Button(
  {
    className,
    variant = "secondary",
    size = "md",
    loading = false,
    fullWidth = false,
    disabled,
    type = "button",
    children,
    ...props
  },
  ref,
) {
  const isDisabled = disabled || loading;

  return (
    <button
      ref={ref}
      type={type}
      disabled={isDisabled}
      aria-busy={loading || undefined}
      className={cn(
        "inline-flex items-center justify-center gap-2 transition-all duration-150 cursor-pointer select-none",
        "focus-visible:outline-2 focus-visible:outline-offset-2",
        "disabled:cursor-not-allowed disabled:opacity-60 disabled:shadow-none disabled:active:scale-100",
        variantClasses[variant],
        sizeClasses[size],
        fullWidth && "w-full",
        className,
      )}
      {...props}
    >
      {loading ? <SpinnerIcon className="h-5 w-5 animate-spin shrink-0" /> : null}
      <span>{children}</span>
    </button>
  );
});
