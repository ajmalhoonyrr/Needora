"use client";

import { useParams } from "next/navigation";
import { PageHeader, Card } from "@/components/admin/ui";
import { useAdminData } from "@/lib/admin-api";
import type { KnowledgeItem } from "@/data/admin-ai";
import type { ApiCategory } from "@/data/admin-catalogue";
import LoadNote from "../../../staff/_components/LoadNote";
import KnowledgeForm from "./KnowledgeForm";

// A-34 Knowledge Item Editor & Retrieval Test ("new" opens an empty form)
export default function KnowledgeItemPage() {
  const { id } = useParams<{ id: string }>();
  const isNew = id === "new";
  const item = useAdminData<KnowledgeItem>(isNew ? null : `/admin/ai/knowledge/${id}`, []);
  const categories = useAdminData<{ items: ApiCategory[] }>("/admin/categories", []);
  const ready = categories.data && (isNew || item.data);

  return (
    <>
      <PageHeader title={isNew ? "New knowledge item" : (item.data?.title ?? "Knowledge item")} back={{ href: "/admin/ai/knowledge", label: "Knowledge Base" }} />
      {ready ? (
        <KnowledgeForm key={item.data?.id ?? "new"} item={item.data} categories={categories.data!.items} />
      ) : (
        <Card>
          <LoadNote loading={categories.loading || item.loading} error={item.error ?? categories.error} />
        </Card>
      )}
    </>
  );
}
