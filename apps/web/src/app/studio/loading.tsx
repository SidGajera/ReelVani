import { Container, Skeleton } from "@/components/ui";

export default function StudioLoading() {
  return (
    <main className="min-h-dvh bg-bg py-8">
      <Container size="default">
        <Skeleton className="h-8 w-44" />
        <Skeleton className="mt-4 h-24 w-full" />
        <Skeleton className="mt-4 h-40 w-full" />
      </Container>
    </main>
  );
}
