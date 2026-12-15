"use client";

import { useState } from "react";
import { PageHeader, ButtonLink, Card, DataTable, Pill, KeyValues, InfoNote, Split } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { api, rupees, shortDate, useAdminData, ApiError } from "@/lib/admin-api";
import { stateTone, categoryState, type ApiCategory } from "@/data/admin-catalogue";
import type { AuditEntry } from "@/data/admin-staff";
import CatalogueFooter from "./_components/CatalogueFooter";
import LoadNote from "../staff/_components/LoadNote";
import { useCategories } from "./_components/useCategory";

const arrowBtn = "flex size-7 items-center justify-center rounded-lg border border-line text-muted hover:text-brand-ink disabled:opacity-40";

// A-06 Service catalogue
export default function CataloguePage() {
  const { data, loading, error, reload } = useCategories();
  const [order, setOrder] = useState<ApiCategory[] | null>(null); // only while reordering
  const [selectedSlug, setSelectedSlug] = useState("");
  const [reordering, setReordering] = useState(false);
  const [saveError, setSaveError] = useState("");

  const rows = order ?? data?.items ?? [];
  const selected = rows.find((c) => c.slug === selectedSlug) ?? rows[0];

  // last audit row of the selected category = last edit
  const lastEdit = useAdminData<{ items: AuditEntry[] }>(
    selected ? `/admin/audit?target_type=category&target_id=${selected.id}&limit=1` : null,
    ["catalogue."],
  ).data?.items[0];

  function move(index: number, step: number) {
    const next = [...rows];
    const [item] = next.splice(index, 1);
    next.splice(index + step, 0, item);
    setOrder(next);
  }

  async function toggleReorder() {
    if (!reordering) {
      setOrder(rows);
      setReordering(true);
      return;
    }
    // save the new positions of the rows that moved
    setSaveError("");
    try {
      for (const [i, c] of rows.entries()) {
        if (c.sort_order !== i + 1) {
          await api(`/admin/categories/${c.id}`, { method: "PATCH", body: { sort_order: i + 1, reason: "Catalogue reordered" } });
        }
      }
      await reload();
    } catch (e) {
      setSaveError(e instanceof ApiError ? e.message : "Could not save the new order.");
    }
    setOrder(null);
    setReordering(false);
  }

  return (
    <>
      <PageHeader
        title="Service Catalogue"
        text="Categories, subcategories and services"
        actions={
          <ConfirmAction
            label="Add category"
            variant="primary"
            title="Request a new category"
            text="New top-level categories need Super Admin approval. Describe the category and why it is needed."
            confirmLabel="Send request"
            done="Request sent to Super Admin"
            // no create endpoint yet, see backend-gaps.md
            onConfirm={(reason) => api("/admin/categories/requests", { body: { note: reason } })}
          />
        }
      />

      <Split
        side={
          selected && (
            <Card title={`Selected: ${selected.name}`}>
              <KeyValues
                items={[
                  { label: "Visit fee", value: rupees(selected.visit_fee) },
                  { label: "Last edited", value: lastEdit ? shortDate(lastEdit.created_at) : "-" },
                  { label: "Editor", value: lastEdit?.admin ?? "-" },
                  { label: "Approved pros", value: selected.pros_approved ?? 0 },
                ]}
              />
              <div className="mt-3 flex flex-col gap-3">
                <InfoNote>Changes go live in all apps as soon as they are saved.</InfoNote>
                <ButtonLink href={`/admin/catalogue/${selected.slug}`} variant="primary">
                  Open editor
                </ButtonLink>
              </div>
            </Card>
          )
        }
      >
        <Card
          title="Categories"
          action={
            <button type="button" onClick={toggleReorder} aria-pressed={reordering} className="text-[12.5px] font-semibold text-brand-ink hover:underline">
              {reordering ? "Done" : "Reorder"}
            </button>
          }
        >
          {saveError && (
            <div className="mb-3">
              <InfoNote tone="red">{saveError}</InfoNote>
            </div>
          )}
          {!data ? (
            <LoadNote loading={loading} error={error} />
          ) : (
            <DataTable
              rows={rows}
              rowKey={(c) => c.slug}
              columns={[
                {
                  label: "Category",
                  cell: (c) => (
                    <button
                      type="button"
                      onClick={() => setSelectedSlug(c.slug)}
                      aria-pressed={selected?.slug === c.slug}
                      className={`font-semibold hover:underline ${selected?.slug === c.slug ? "text-brand-ink" : "text-ink"}`}
                    >
                      {c.name}
                    </button>
                  ),
                },
                { label: "Subcategories", cell: (c) => c.subcategories.length },
                { label: "Jobs", cell: (c) => c.jobs_total ?? 0 },
                {
                  label: "State",
                  cell: (c) => (
                    <div className="flex items-center justify-between gap-2">
                      <Pill tone={stateTone[categoryState(c)]}>{categoryState(c)}</Pill>
                      {reordering && (
                        <span className="flex gap-1">
                          <button type="button" onClick={() => move(rows.indexOf(c), -1)} disabled={rows.indexOf(c) === 0} aria-label={`Move ${c.name} up`} className={arrowBtn}>
                            ↑
                          </button>
                          <button type="button" onClick={() => move(rows.indexOf(c), 1)} disabled={rows.indexOf(c) === rows.length - 1} aria-label={`Move ${c.name} down`} className={arrowBtn}>
                            ↓
                          </button>
                        </span>
                      )}
                    </div>
                  ),
                },
              ]}
            />
          )}
        </Card>
      </Split>

      <CatalogueFooter />
    </>
  );
}
