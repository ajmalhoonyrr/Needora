"use client";

import { PageHeader, Card, DataTable, Pill, KeyValues, Split } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { api, useAdminData } from "@/lib/admin-api";
import { checklist, stateTone, type SkillRow } from "@/data/admin-catalogue";
import EditorNav from "../../_components/EditorNav";
import CatalogueFooter from "../../_components/CatalogueFooter";
import CategoryLoading from "../../_components/CategoryLoading";
import LoadNote from "../../../staff/_components/LoadNote";
import { useCategory } from "../../_components/useCategory";

// A-27 Skill & verification profile editor
// GET /admin/skills is not in the backend yet (see backend-gaps.md).
export default function SkillsEditorPage() {
  const { category, data: categories, loading, error } = useCategory();
  const skills = useAdminData<{ items: SkillRow[] }>("/admin/skills", ["catalogue."]);
  if (!category) return <CategoryLoading loading={loading} error={error} />;

  // skills of this category first, then the rest of the catalogue
  const all = skills.data?.items ?? [];
  const rows = [...all.filter((s) => s.category_slug === category.slug), ...all.filter((s) => s.category_slug !== category.slug)];
  const categoryName = (slug: string) => categories?.items.find((c) => c.slug === slug)?.name ?? slug;

  return (
    <>
      <PageHeader
        title="Skills & Verification"
        text="What each skill requires"
        back={{ href: "/admin/catalogue", label: "Catalogue" }}
        actions={
          <ConfirmAction
            label="Assign checklist"
            variant="primary"
            title="Assign verification checklist"
            done="Checklist assigned to the selected skills"
            onConfirm={(reason) => api(`/admin/categories/${category.id}/checklist`, { method: "PUT", body: { items: checklist.map((c) => c.title), reason } })}
          />
        }
      />
      <EditorNav slug={category.slug} />

      <Split
        side={
          <Card title="Checklist">
            <KeyValues items={checklist.map((item) => ({ label: item.title, value: item.text }))} />
          </Card>
        }
      >
        <Card title="Skills">
          {!skills.data ? (
            <LoadNote loading={skills.loading} error={skills.error} />
          ) : rows.length === 0 ? (
            <p className="text-[13.5px] text-muted">No skills added yet.</p>
          ) : (
            <DataTable
              rows={rows}
              rowKey={(s) => `${s.category_slug}-${s.name}`}
              columns={[
                { label: "Skill", cell: (s) => <span className="font-semibold text-ink">{s.name}</span> },
                { label: "Category", cell: (s) => categoryName(s.category_slug) },
                { label: "Required docs", cell: (s) => s.docs },
                { label: "Status", cell: (s) => <Pill tone={stateTone[s.status]}>{s.status}</Pill> },
              ]}
            />
          )}
        </Card>
      </Split>

      <CatalogueFooter />
    </>
  );
}
