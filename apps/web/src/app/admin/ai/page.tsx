import type { Metadata } from "next";
import { AdminAiPanel } from "@/components/admin/admin-ai-panel";

export const metadata: Metadata = {
  title: "Admin AI Gateway",
  description: "Admin-only provider controls, routing order, kill switch, and cost alerts.",
};

export default function AdminAiPage() {
  return <AdminAiPanel />;
}
