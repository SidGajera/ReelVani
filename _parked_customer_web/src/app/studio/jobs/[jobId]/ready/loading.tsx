import { Container, Skeleton } from "@/components/ui";

export default function JobReadyLoading() {
  return (
    <main className="min-h-dvh bg-bg py-8">
      <Container size="default">
        <Skeleton className="h-8 w-44" />
        <Skeleton className="mt-4 h-72 w-full" />
      </Container>
    </main>
  );
}
