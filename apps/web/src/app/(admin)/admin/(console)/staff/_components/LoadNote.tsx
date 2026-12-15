import { InfoNote } from "@/components/admin/ui";

// Loading / error line shown while a screen waits for the API.
export default function LoadNote({ loading, error }: { loading: boolean; error: { message: string } | null }) {
  if (error) return <InfoNote tone="red">{error.message}</InfoNote>;
  if (loading) return <p className="py-6 text-center text-[13.5px] text-muted">Loading...</p>;
  return null;
}
