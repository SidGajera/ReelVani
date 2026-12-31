import { Container, Skeleton } from "@/components/ui";

export default function BusinessLoading() {
  return (
    <main className="min-h-dvh bg-bg py-6 sm:py-10" aria-busy="true">
      <Container size="default">
        <div className="flex items-center justify-between">
          <Skeleton className="h-8 w-32 rounded-xl" />
          <Skeleton className="h-7 w-24 rounded-full" />
        </div>
        <Skeleton className="mt-4 h-1.5 w-full rounded-full" />
        <div className="mt-8 grid gap-6 lg:grid-cols-[minmax(0,560px)_minmax(0,1fr)]">
          <div className="card-surface p-6 sm:p-8 flex flex-col gap-5">
            <Skeleton className="h-6 w-36 rounded-full" />
            <Skeleton className="h-9 w-4/5" />
            <Skeleton className="h-5 w-full" />
            <Skeleton className="h-12 w-full" />
            <Skeleton className="h-12 w-full" />
            <div className="grid grid-cols-2 gap-3">
              <Skeleton className="h-16 w-full" />
              <Skeleton className="h-16 w-full" />
              <Skeleton className="h-16 w-full" />
              <Skeleton className="h-16 w-full" />
            </div>
            <Skeleton className="h-12 w-full" />
            <Skeleton className="h-13 w-full" />
          </div>
          <div className="hidden lg:block card-surface p-6 h-fit">
            <Skeleton className="h-6 w-40 rounded-full" />
            <Skeleton className="mt-4 h-7 w-3/4" />
            <div className="mt-4 flex flex-wrap gap-2">
              <Skeleton className="h-7 w-28 rounded-full" />
              <Skeleton className="h-7 w-24 rounded-full" />
            </div>
          </div>
        </div>
      </Container>
    </main>
  );
}
