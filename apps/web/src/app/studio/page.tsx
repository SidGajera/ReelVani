import type { Metadata } from "next";
import { YourStudioView } from "@/components/studio/your-studio";

export const metadata: Metadata = {
  title: "Your Studio",
  description: "Recent reels and brand memory chips for your active business.",
};

export default function StudioHomePage() {
  return <YourStudioView />;
}
