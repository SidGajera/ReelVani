import type { Metadata } from "next";
import { BusinessesManager } from "@/components/onboarding/businesses-manager";

export const metadata: Metadata = {
  title: "Your businesses",
  description: "Switch between your businesses or add a new shop to Your Studio.",
};

export default function BusinessesPage() {
  return <BusinessesManager />;
}
