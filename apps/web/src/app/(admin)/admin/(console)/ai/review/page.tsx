import { PageHeader, ComingSoon } from "@/components/admin/ui";

// A-08 AI Review Queue (AI module not built yet)
export default function AiReviewPage() {
  return (
    <>
      <PageHeader title="AI Review Queue" text="Cases waiting for a human decision" />
      <ComingSoon title="Review queue is on the way" text="Cases where the AI is unsure or sees a safety risk will wait here for a staff decision." />
    </>
  );
}
