import type { Metadata } from "next";
import { IntroSlider } from "@/components/onboarding/intro-slider";

export const metadata: Metadata = {
  title: "Welcome to Reelvani",
  description: "5 quick slides showing how Your Studio turns clips into vertical reels.",
};

export default function IntroPage() {
  return <IntroSlider />;
}
