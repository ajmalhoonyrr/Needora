"use client";

import { useState } from "react";
import { PageHeader, Card, Pill, InfoNote, Split } from "@/components/admin/ui";
import { ConfirmAction, Toggle } from "@/components/admin/interactive";
import { api, label, useAdminData } from "@/lib/admin-api";
import type { SafetyRule } from "@/data/admin-catalogue";
import EditorNav from "../../_components/EditorNav";
import CatalogueFooter from "../../_components/CatalogueFooter";
import CategoryLoading from "../../_components/CategoryLoading";
import LoadNote from "../../../staff/_components/LoadNote";
import { useCategory } from "../../_components/useCategory";

// A-28 Category safety policy editor
// High-risk tags + safety note come from the category. The on/off rules have no table yet (see backend-gaps.md).
export default function SafetyEditorPage() {
  const { category, loading, error } = useCategory();
  const rules = useAdminData<{ items: SafetyRule[] }>(category ? `/admin/categories/${category.id}/safety-rules` : null, ["catalogue."]);
  const [changed, setChanged] = useState<Record<string, boolean>>({});
  if (!category) return <CategoryLoading loading={loading} error={error} />;

  const list = (rules.data?.items ?? []).map((r) => ({ ...r, on: changed[r.label] ?? r.on }));
  const risks = category.risk_tags ?? [];

  return (
    <>
      <PageHeader
        title="Safety Policy"
        text={`${category.name} · high-risk rules`}
        back={{ href: "/admin/catalogue", label: "Catalogue" }}
        actions={
          <ConfirmAction
            label="Save"
            variant="primary"
            title="Save safety policy"
            done="Safety policy saved"
            onConfirm={async (reason) => {
              await api(`/admin/categories/${category.id}/safety-rules`, { method: "PUT", body: { rules: list, reason } });
              setChanged({});
              rules.reload();
            }}
          />
        }
      />
      <EditorNav slug={category.slug} />

      <Split
        side={
          <Card title="High-risk services">
            {risks.length === 0 ? (
              <p className="text-[13.5px] text-muted">No high-risk services in this category.</p>
            ) : (
              <ul className="flex flex-col gap-2.5">
                {risks.map((tag) => (
                  <li key={tag} className="flex items-center justify-between gap-3 rounded-xl bg-canvas px-3.5 py-3">
                    <span>
                      <span className="block text-[13.5px] font-semibold text-ink">{label(tag)}</span>
                      {category.safety_note && <span className="block text-[12px] text-muted">{category.safety_note}</span>}
                    </span>
                    <Pill tone="red">High</Pill>
                  </li>
                ))}
              </ul>
            )}
          </Card>
        }
      >
        <Card title="Safety rules">
          {!rules.data ? (
            <LoadNote loading={rules.loading} error={rules.error} />
          ) : (
            <div className="divide-y divide-[#eef2f8]">
              {list.map((rule) => (
                <Toggle key={rule.label} label={rule.label} checked={rule.on} onChange={(on) => setChanged({ ...changed, [rule.label]: on })} />
              ))}
            </div>
          )}
          <div className="mt-3">
            <InfoNote tone="amber">Proposed safety rules. Pending policy sign-off by the team.</InfoNote>
          </div>
        </Card>
      </Split>

      <CatalogueFooter />
    </>
  );
}
