"use client";

import { Button, Container } from "@/components/ui";

export default function GenerateError({ reset }: { reset: () => void }) {
  return (
    <main className="min-h-dvh bg-bg py-10">
      <Container size="default">
        <div className="card-surface p-6">
          <h1 className="font-heading text-xl font-bold text-ink">Could not load export options</h1>
          <Button className="mt-4" variant="primary" onClick={reset}>
            Try again
          </Button>
        </div>
      </Container>
    </main>
  );
}
