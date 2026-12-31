import type { Metadata } from "next";
import { VideoEditorLoader } from "@/components/studio/video-editor-loader";

export const metadata: Metadata = {
  title: "Edit reel",
  description: "Non-destructive 9:16 timeline editor playing client-side from proxy video.",
};

export default async function EditProjectPage({
  params,
}: {
  params: Promise<{ projectId: string }>;
}) {
  const { projectId } = await params;
  return <VideoEditorLoader projectId={projectId} />;
}
