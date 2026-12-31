import Link from "next/link";
import { routes } from "@/lib/routes";
import { Container } from "@/components/ui";

export default function GenerateNotFound() {
  return (
    <main className="min-h-dvh bg-bg py-10">
      <Container size="default">
        <div className="card-surface p-6">
          <h1 className="font-heading text-xl font-bold text-ink">Project not found</h1>
          <Link href={routes.studio} className="mt-3 inline-block text-sm font-semibold text-accent hover:underline">
            Back to Your Studio
          </Link>
        </div>
      </Container>
    </main>
  );
}
