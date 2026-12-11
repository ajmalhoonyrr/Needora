import { notFound } from "next/navigation";
import { PageHeader } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { knowledgeItems, getKnowledgeItem, configActivity, configRelated } from "@/data/admin-ai";
import BottomCards from "../../_components/BottomCards";
import KnowledgeEditor from "./KnowledgeEditor";

// demo ids are known ahead of time ("new" opens a blank draft)
export const instant = false;

export function generateStaticParams() {
  return [...knowledgeItems.map((k) => ({ id: k.id })), { id: "new" }];
}

// A-34 Knowledge Item Editor & Retrieval Test
export default async function KnowledgeItemPage(props: PageProps<"/admin/ai/knowledge/[id]">) {
  const { id } = await props.params;
  const item = getKnowledgeItem(id);
  if (!item) notFound();

  return (
    <>
      <PageHeader
        title="Knowledge Item"
        text="Help article used by AI"
        back={{ href: "/admin/ai/knowledge", label: "Knowledge Base" }}
        actions={<ConfirmAction label="Publish" variant="primary" title="Publish this article" done="Article published and queued for indexing" />}
      />

      <KnowledgeEditor item={item} />

      <BottomCards activity={configActivity} related={configRelated} />
    </>
  );
}
