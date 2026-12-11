"use client";

import { useState } from "react";
import { PageHeader, ButtonLink, Card, DataTable, Pill, KeyValues, InfoNote, Split } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { adminCategories, stateTone } from "@/data/admin-catalogue";
import CatalogueFooter from "./_components/CatalogueFooter";

const arrowBtn = "flex size-7 items-center justify-center rounded-lg border border-line text-muted hover:text-brand-ink disabled:opacity-40";

// A-06 Service catalogue
export default function CataloguePage() {
  const [rows, setRows] = useState(adminCategories);
  const [selected, setSelected] = useState(adminCategories[0]);
  const [reordering, setReordering] = useState(false);

  function move(index: number, step: number) {
    const next = [...rows];
    const [item] = next.splice(index, 1);
    next.splice(index + step, 0, item);
    setRows(next);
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
          />
        }
      />

      <Split
        side={
          <Card title={`Selected: ${selected.name}`}>
            <KeyValues
              items={[
                { label: "Version", value: "v12" },
                { label: "Last edited", value: selected.lastEdited },
                { label: "Editor", value: selected.editor },
                { label: "Safety rules", value: `${selected.safetyRules} active` },
              ]}
            />
            <div className="mt-3 flex flex-col gap-3">
              <InfoNote>Changes go live only after publish approval.</InfoNote>
              <ButtonLink href={`/admin/catalogue/${selected.slug}`} variant="primary">
                Open editor
              </ButtonLink>
            </div>
          </Card>
        }
      >
        <Card
          title="Categories"
          action={
            <button type="button" onClick={() => setReordering(!reordering)} aria-pressed={reordering} className="text-[12.5px] font-semibold text-brand-ink hover:underline">
              {reordering ? "Done" : "Reorder"}
            </button>
          }
        >
          <DataTable
            rows={rows}
            rowKey={(c) => c.slug}
            columns={[
              {
                label: "Category",
                cell: (c) => (
                  <button
                    type="button"
                    onClick={() => setSelected(c)}
                    aria-pressed={selected.slug === c.slug}
                    className={`font-semibold hover:underline ${selected.slug === c.slug ? "text-brand-ink" : "text-ink"}`}
                  >
                    {c.name}
                  </button>
                ),
              },
              { label: "Subcategories", cell: (c) => c.subcategoryCount },
              { label: "Services", cell: (c) => c.serviceCount },
              {
                label: "State",
                cell: (c) => (
                  <div className="flex items-center justify-between gap-2">
                    <Pill tone={stateTone[c.state]}>{c.state}</Pill>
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
        </Card>
      </Split>

      <CatalogueFooter />
    </>
  );
}
