import { LiveBoard } from "@/components/admin-shell";
export default async function UserProfilePage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  return <LiveBoard title="User profile" endpoint={`/users/${id}`} />;
}
