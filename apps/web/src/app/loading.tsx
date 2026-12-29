import { Container, Skeleton } from "@/components/ui";

export default function Loading() {
  return (
    <main className="min-h-dvh bg-bg py-8" aria-busy="true">
      <Container size="default" className="flex flex-col gap-6">
        <div className="flex items-center justify-between">
          <Skeleton className="h-8 w-32 rounded-xl" />
          <Skeleton className="h-7 w-24 rounded-full" />
        </div>
        <div className="card-surface p-6 sm:p-8 flex flex-col gap-4">
          <Skeleton className="h-9 w-2/3" />
          <Skeleton className="h-5 w-full max-w-md" />
          <Skeleton className="mt-4 h-12 w-full" />
          <Skeleton className="h-12 w-full" />
          <Skeleton className="mt-2 h-13 w-48" />
        </div>
      </Container>
    </main>
  );
}
