import type { Metadata } from "next";
import { JobProgressReadyView } from "@/components/studio/job-progress-ready";

export const metadata: Metadata = {
  title: "Render progress",
  description: "Track reel rendering progress, cancel safely, retry failed outputs, download, and share.",
};

export default async function JobProgressPage({
  params,
}: {
  params: Promise<{ jobId: string }>;
}) {
  const { jobId } = await params;
  return <JobProgressReadyView jobId={jobId} />;
}
