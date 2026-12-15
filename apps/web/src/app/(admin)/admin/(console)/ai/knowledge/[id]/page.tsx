import { PageHeader, ComingSoon } from "@/components/admin/ui";

// A-34 Knowledge Item Editor (AI module not built yet)
export default function KnowledgeItemPage() {
  return (
    <>
      <PageHeader title="Knowledge Item" text="Help article used by AI" back={{ href: "/admin/ai/knowledge", label: "Knowledge Base" }} />
      <ComingSoon title="Article editor is on the way" text="Articles will be written and tested against AI retrieval here." />
    </>
  );
}
