import type { Metadata } from "next";
import { GenerateOptionsView } from "@/components/studio/generate-options";

export const metadata: Metadata = {
  title: "Generate options",
  description: "Pick export formats and run Policy Shield before rendering your reel.",
};

export default async function GenerateProjectPage({
  params,
}: {
  params: Promise<{ projectId: string }>;
}) {
  const { projectId } = await params;
  return <GenerateOptionsView projectId={projectId} />;
}
