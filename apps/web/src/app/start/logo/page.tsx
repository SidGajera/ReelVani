import type { Metadata } from "next";
import { LogoStep } from "@/components/onboarding/logo-step";

export const metadata: Metadata = {
  title: "Add your logo",
  description: "Upload your shop logo and auto-pick one accessible brand tint.",
};

export default function LogoPage() {
  return <LogoStep />;
}
