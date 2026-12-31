"use client";

import dynamic from "next/dynamic";
import { Container, Skeleton } from "@/components/ui";

const DynamicVideoEditor = dynamic(
  () => import("./video-editor").then((m) => m.VideoEditor),
  {
    ssr: false,
    loading: () => (
      <main className="min-h-dvh bg-bg py-8">
        <Container size="default">
          <Skeleton className="h-10 w-48" />
          <Skeleton className="mt-4 h-[520px] w-full rounded-3xl" />
        </Container>
      </main>
    ),
  },
);

export function VideoEditorLoader({ projectId }: { projectId: string }) {
  return <DynamicVideoEditor projectId={projectId} />;
}
