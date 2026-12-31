import { Suspense } from "react";
import type { Metadata } from "next";
import { OtpVerifyForm } from "@/components/auth/otp-verify-form";
import { Container, Skeleton } from "@/components/ui";

export const metadata: Metadata = {
  title: "Enter code",
  description: "Verify the 6-digit code sent to your mobile number.",
};

export default function VerifyOtpPage() {
  return (
    <Suspense
      fallback={
        <main className="min-h-dvh bg-bg py-10">
          <Container size="narrow">
            <Skeleton className="h-72 w-full rounded-3xl" />
          </Container>
        </main>
      }
    >
      <OtpVerifyForm />
    </Suspense>
  );
}
