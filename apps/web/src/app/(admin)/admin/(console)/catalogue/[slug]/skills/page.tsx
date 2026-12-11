import { notFound } from "next/navigation";
import { PageHeader, Card, DataTable, Pill, KeyValues, Split } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { adminCategories, getAdminCategory, skills, checklist, stateTone } from "@/data/admin-catalogue";
import EditorNav from "../../_components/EditorNav";
import CatalogueFooter from "../../_components/CatalogueFooter";

export const instant = false;

export function generateStaticParams() {
  return adminCategories.map((c) => ({ slug: c.slug }));
}

// A-27 Skill & verification profile editor
export default async function SkillsEditorPage(props: PageProps<"/admin/catalogue/[slug]/skills">) {
  const { slug } = await props.params;
  const category = getAdminCategory(slug);
  if (!category) notFound();

  // skills of this category first, then the rest of the catalogue
  const rows = [...skills.filter((s) => s.category === slug), ...skills.filter((s) => s.category !== slug)];
  const categoryName = (s: string) => getAdminCategory(s)?.name ?? s;

  return (
    <>
      <PageHeader
        title="Skills & Verification"
        text="What each skill requires"
        back={{ href: "/admin/catalogue", label: "Catalogue" }}
        actions={<ConfirmAction label="Assign checklist" variant="primary" title="Assign verification checklist" done="Checklist assigned to the selected skills" />}
      />
      <EditorNav slug={slug} />

      <Split
        side={
          <Card title="Checklist">
            <KeyValues items={checklist.map((item) => ({ label: item.title, value: item.text }))} />
          </Card>
        }
      >
        <Card title="Skills">
          <DataTable
            rows={rows}
            rowKey={(s) => s.name}
            columns={[
              { label: "Skill", cell: (s) => <span className="font-semibold text-ink">{s.name}</span> },
              { label: "Category", cell: (s) => categoryName(s.category) },
              { label: "Required docs", cell: (s) => s.docs },
              { label: "Status", cell: (s) => <Pill tone={stateTone[s.status]}>{s.status}</Pill> },
            ]}
          />
        </Card>
      </Split>

      <CatalogueFooter />
    </>
  );
}
