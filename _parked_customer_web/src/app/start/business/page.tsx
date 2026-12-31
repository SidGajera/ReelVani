import type { Metadata } from "next";
import { getMessages } from "@/i18n";
import { BusinessDetailsForm } from "@/components/onboarding/business-details-form";

const t = getMessages("en");

export const metadata: Metadata = {
  title: t.business.pageTitle,
  description: t.business.subheading,
};

export default function BusinessDetailsPage() {
  return <BusinessDetailsForm />;
}
