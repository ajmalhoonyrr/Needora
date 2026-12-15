import { Card, EmptyState, ButtonLink } from "@/components/admin/ui";
import LoadNote from "../../staff/_components/LoadNote";

// Shown by the category editor pages until the category is loaded (or when the slug is wrong).
export default function CategoryLoading({ loading, error }: { loading: boolean; error: { message: string } | null }) {
  if (loading || error) {
    return (
      <Card>
        <LoadNote loading={loading} error={error} />
      </Card>
    );
  }
  return (
    <Card>
      <EmptyState title="Category not found" text="It may have been renamed." action={<ButtonLink href="/admin/catalogue">Back to catalogue</ButtonLink>} />
    </Card>
  );
}
