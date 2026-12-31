import type { Metadata } from "next";
import { OtpRequestForm } from "@/components/auth/otp-request-form";

export const metadata: Metadata = {
  title: "Create your studio",
  description: "Sign in with your mobile number to open Your Studio on Reelvani.",
};

export default function SignInPage() {
  return <OtpRequestForm />;
}
