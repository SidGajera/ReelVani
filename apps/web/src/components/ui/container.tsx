import type { HTMLAttributes } from "react";
import { cn } from "@/lib/cn";

export type ContainerSize = "narrow" | "default" | "wide";

export interface ContainerProps extends HTMLAttributes<HTMLDivElement> {
  size?: ContainerSize;
}

const sizeClasses: Record<ContainerSize, string> = {
  narrow: "max-w-[520px]",
  default: "max-w-[960px]",
  wide: "max-w-[1200px]",
};

export function Container({ size = "default", className, children, ...props }: ContainerProps) {
  return (
    <div
      className={cn("mx-auto w-full px-4 sm:px-6", sizeClasses[size], className)}
      {...props}
    >
      {children}
    </div>
  );
}
