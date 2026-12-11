import { notFound } from "next/navigation";
import { PageHeader, Card, Pill, InfoNote, Split } from "@/components/admin/ui";
import { ConfirmAction, Toggle } from "@/components/admin/interactive";
import { adminCategories, getAdminCategory, safetyPolicies } from "@/data/admin-catalogue";
import EditorNav from "../../_components/EditorNav";
import CatalogueFooter from "../../_components/CatalogueFooter";

export const instant = false;

export function generateStaticParams() {
  return adminCategories.map((c) => ({ slug: c.slug }));
}

// A-28 Category safety policy editor
export default async function SafetyEditorPage(props: PageProps<"/admin/catalogue/[slug]/safety">) {
  const { slug } = await props.params;
  const category = getAdminCategory(slug);
  if (!category) notFound();
  const policy = safetyPolicies[slug];

  return (
    <>
      <PageHeader
        title="Safety Policy"
        text={`${category.name} · high-risk rules`}
        back={{ href: "/admin/catalogue", label: "Catalogue" }}
        actions={<ConfirmAction label="Save" variant="primary" title="Save safety policy" done="Safety policy saved for sign-off" />}
      />
      <EditorNav slug={slug} />

      <Split
        side={
          <Card title="High-risk services">
            {policy.highRisk.length === 0 ? (
              <p className="text-[13.5px] text-muted">No high-risk services in this category.</p>
            ) : (
              <ul className="flex flex-col gap-2.5">
                {policy.highRisk.map((item) => (
                  <li key={item.service} className="flex items-center justify-between gap-3 rounded-xl bg-canvas px-3.5 py-3">
                    <span>
                      <span className="block text-[13.5px] font-semibold text-ink">{item.service}</span>
                      <span className="block text-[12px] text-muted">{item.note}</span>
                    </span>
                    <Pill tone={item.level === "High" ? "red" : "amber"}>{item.level}</Pill>
                  </li>
                ))}
              </ul>
            )}
          </Card>
        }
      >
        <Card title="Safety rules">
          <div className="divide-y divide-[#eef2f8]">
            {policy.rules.map((rule) => (
              <Toggle key={rule.label} label={rule.label} defaultOn={rule.on} />
            ))}
          </div>
          <div className="mt-3">
            <InfoNote tone="amber">Proposed safety rules. Pending policy sign-off by the team.</InfoNote>
          </div>
        </Card>
      </Split>

      <CatalogueFooter />
    </>
  );
}
