import { PageHeader, ComingSoon } from "@/components/admin/ui";

// A-09 Knowledge Base (AI module not built yet)
export default function KnowledgePage() {
  return (
    <>
      <PageHeader title="Knowledge Base" text="Items that ground AI answers" />
      <ComingSoon title="Knowledge base is on the way" text="Help articles the AI uses to answer customers will be managed here." />
    </>
  );
}
