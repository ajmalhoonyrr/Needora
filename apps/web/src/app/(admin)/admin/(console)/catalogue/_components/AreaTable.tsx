"use client";

import { useState } from "react";
import { PageHeader, Card, DataTable, Pill, buttonClass, type Column } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { TextField } from "@/components/ui/FormFields";
import { areaColumns, serviceAreas, stateTone, type AreaRow } from "@/data/admin-catalogue";
import SavedNote from "./SavedNote";
import CatalogueFooter from "./CatalogueFooter";

// A-54 which categories are offered in each service area. Click Yes/No to switch.
export default function AreaTable() {
  const [rows, setRows] = useState(serviceAreas);
  const [open, setOpen] = useState(false);
  const [error, setError] = useState("");
  const [note, setNote] = useState("");
  const [formKey, setFormKey] = useState(0);

  function toggle(area: string, slug: string) {
    setRows(rows.map((r) => (r.area === area ? { ...r, available: { ...r.available, [slug]: !r.available[slug] } } : r)));
    setNote("Change saved to the draft. It goes live after publish approval.");
  }

  function handleAdd(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const area = String(new FormData(e.currentTarget).get("area")).trim();
    if (!area) {
      setError("Enter the area name.");
      return;
    }
    if (rows.some((r) => r.area.toLowerCase() === area.toLowerCase())) {
      setError("This area is already listed.");
      return;
    }
    setRows([...rows, { area, available: {}, status: "Draft" }]);
    setNote(`${area} added as a draft area.`);
    setOpen(false);
  }

  const columns: Column<AreaRow>[] = [
    { label: "Area", cell: (r) => <span className="font-semibold text-ink">{r.area}</span> },
    ...areaColumns.map((col) => ({
      label: col.label,
      cell: (r: AreaRow) => {
        const on = Boolean(r.available[col.slug]);
        return (
          <button
            type="button"
            onClick={() => toggle(r.area, col.slug)}
            aria-label={`${col.label} in ${r.area}: ${on ? "available" : "not available"}. Click to change.`}
            className={`rounded-lg px-3 py-1 text-[12.5px] font-semibold ${on ? "bg-[#e8f7f0] text-[#027a50]" : "bg-[#eef2f8] text-muted"} hover:ring-2 hover:ring-brand/30`}
          >
            {on ? "Yes" : "No"}
          </button>
        );
      },
    })),
    { label: "Status", cell: (r) => <Pill tone={stateTone[r.status]}>{r.status}</Pill> },
  ];

  return (
    <>
      <PageHeader
        title="Service Areas"
        text="Where each category is available"
        back={{ href: "/admin/catalogue", label: "Catalogue" }}
        actions={
          <button
            type="button"
            onClick={() => {
              setError("");
              setFormKey(formKey + 1);
              setOpen(true);
            }}
            className={buttonClass("primary")}
          >
            Add area
          </button>
        }
      />

      <Card>
        {note && (
          <div className="mb-3">
            <SavedNote>{note}</SavedNote>
          </div>
        )}
        <DataTable rows={rows} rowKey={(r) => r.area} columns={columns} />
      </Card>

      <CatalogueFooter />

      <Modal open={open} onClose={() => setOpen(false)} title="Add area" text="New areas start as a draft with every category switched off.">
        <form key={formKey} onSubmit={handleAdd} noValidate className="flex flex-col gap-4">
          <TextField label="Area name" name="area" placeholder="e.g. Arifwala" error={error} />
          <div className="flex justify-end gap-2.5">
            <button type="button" onClick={() => setOpen(false)} className={buttonClass("ghost")}>
              Cancel
            </button>
            <button type="submit" className={buttonClass("primary")}>
              Add
            </button>
          </div>
        </form>
      </Modal>
    </>
  );
}
