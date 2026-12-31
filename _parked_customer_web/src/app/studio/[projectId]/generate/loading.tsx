import { Container, Skeleton } from "@/components/ui";

export default function GenerateLoading() {
  return (
    <main className="min-h-dvh bg-bg py-8">
      <Container size="default">
        <Skeleton className="h-8 w-48" />
        <Skeleton className="mt-4 h-36 w-full" />
        <Skeleton className="mt-4 h-64 w-full" />
      </Container>
    </main>
  );
}
