"use client";

import { PageHeader, Card, InfoNote, Split } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { api, label, timeAgo, useAdminData } from "@/lib/admin-api";
import type { AuditEntry } from "@/data/admin-staff";
import CatalogueFooter from "../_components/CatalogueFooter";
import LoadNote from "../../staff/_components/LoadNote";

const signStyle = { "+": "bg-[#e8f7f0] text-[#027a50]", "-": "bg-[#fdecec] text-[#b42318]", "": "bg-[#eef2f8] text-muted" };

const releaseSteps = [
  { title: "Change saved", done: true },
  { title: "Preview checked", done: true },
  { title: "Publish", done: false },
];

// add -> "+", hide -> "-", anything else -> ""
function sign(a: AuditEntry): "+" | "-" | "" {
  if (a.action.endsWith("_add")) return "+";
  const changes = (a.meta?.changes ?? {}) as Record<string, string>;
  if (a.meta?.active === false || changes.is_active === "False") return "-";
  return "";
}

// A-30 Catalogue publish preview & rollback
// Catalogue versions / rollback are not in the backend yet (see backend-gaps.md); the list shows the latest saved changes.
export default function PublishPage() {
  const { data, loading, error } = useAdminData<{ items: AuditEntry[] }>("/admin/audit?target_type=category&limit=10", ["catalogue."]);

  return (
    <>
      <PageHeader
        title="Publish Preview"
        text="Review the latest catalogue changes"
        back={{ href: "/admin/catalogue/categories", label: "Versions" }}
        actions={
          <>
            <ConfirmAction
              label="Rollback"
              variant="danger"
              title="Roll back the catalogue"
              text="The previous version goes back live in all apps. Past jobs keep their history. A reason is required for the audit log."
              done="Catalogue rolled back"
              onConfirm={(reason) => api("/admin/catalogue/rollback", { body: { reason } })}
            />
            <ConfirmAction
              label="Publish"
              variant="primary"
              title="Publish the catalogue"
              text="Customers, professionals and the AI service get the new catalogue. A reason is required for the audit log."
              done="Catalogue published"
              onConfirm={(reason) => api("/admin/catalogue/publish", { body: { reason } })}
            />
          </>
        }
      />

      <Split
        side={
          <Card title="Release steps">
            <ol className="flex flex-col gap-3">
              {releaseSteps.map((step, i) => (
                <li key={step.title} className="flex items-center gap-3">
                  <span
                    className={`flex size-7 shrink-0 items-center justify-center rounded-full text-[12px] font-semibold ${
                      step.done ? "bg-[#019762] text-white" : "border-[1.5px] border-[#d5deef] text-muted"
                    }`}
                  >
                    {step.done ? "✓" : i + 1}
                  </span>
                  <span className="block text-[13.5px] font-medium text-ink">{step.title}</span>
                  <span className="sr-only">{step.done ? "(done)" : "(next)"}</span>
                </li>
              ))}
            </ol>
            <div className="mt-4">
              <InfoNote>Saved changes are already live. Rollback needs catalogue versions on the server.</InfoNote>
            </div>
          </Card>
        }
      >
        <Card title="Latest changes">
          {!data ? (
            <LoadNote loading={loading} error={error} />
          ) : data.items.length === 0 ? (
            <p className="text-[13.5px] text-muted">No catalogue changes yet.</p>
          ) : (
            <ul className="flex flex-col gap-2.5">
              {data.items.map((change) => (
                <li key={change.id} className="flex items-center gap-3 text-[13.5px] text-ink">
                  <span aria-hidden="true" className={`flex size-6 shrink-0 items-center justify-center rounded-md font-semibold ${signStyle[sign(change)]}`}>
                    {sign(change) || "="}
                  </span>
                  {label(change.action)}
                  {change.meta?.name ? `: ${String(change.meta.name)}` : ""}
                  <span className="ml-auto text-[12px] text-muted">{timeAgo(change.created_at)}</span>
                </li>
              ))}
            </ul>
          )}
        </Card>
      </Split>

      <CatalogueFooter />
    </>
  );
}
