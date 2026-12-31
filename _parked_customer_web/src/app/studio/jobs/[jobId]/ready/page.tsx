import type { Metadata } from "next";
import { JobProgressReadyView } from "@/components/studio/job-progress-ready";

export const metadata: Metadata = {
  title: "Ready to download",
  description: "Preview, download, ZIP bundle, and share your finished reel.",
};

export default async function JobReadyPage({
  params,
}: {
  params: Promise<{ jobId: string }>;
}) {
  const { jobId } = await params;
  return <JobProgressReadyView jobId={jobId} />;
}
