"use client";

import { useState } from "react";
import { PageHeader, Card, DataTable, Pill, InfoNote, buttonClass, type Column } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { TextField } from "@/components/ui/FormFields";
import { api, useAdminData, ApiError } from "@/lib/admin-api";
import { stateTone, type ApiZone } from "@/data/admin-catalogue";
import SavedNote from "./SavedNote";
import CatalogueFooter from "./CatalogueFooter";
import LoadNote from "../../staff/_components/LoadNote";

// A-54 service areas (zones). Click Yes/No to switch an area on or off.
// Per-category availability is not stored by the backend yet (see backend-gaps.md).
export default function AreaTable() {
  const { data, loading, error, reload } = useAdminData<{ items: ApiZone[] }>("/admin/zones", ["catalogue."]);
  const rows = data?.items ?? [];
  const [open, setOpen] = useState(false);
  const [errors, setErrors] = useState<{ area?: string; city?: string }>({});
  const [note, setNote] = useState("");
  const [failed, setFailed] = useState("");
  const [formKey, setFormKey] = useState(0);

  async function toggle(zone: ApiZone) {
    setFailed("");
    try {
      const { id, ...body } = zone;
      await api(`/admin/zones/${id}`, { method: "PATCH", body: { ...body, is_active: !zone.is_active } });
      setNote(`${zone.name} is now ${zone.is_active ? "switched off" : "live"}.`);
      reload();
    } catch (e) {
      setFailed(e instanceof ApiError ? e.message : "Could not save the change.");
    }
  }

  async function handleAdd(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = new FormData(e.currentTarget);
    const area = String(form.get("area")).trim();
    const city = String(form.get("city")).trim();
    const next: typeof errors = {};
    if (!area) next.area = "Enter the area name.";
    else if (rows.some((r) => r.name.toLowerCase() === area.toLowerCase() && r.city.toLowerCase() === city.toLowerCase())) next.area = "This area is already listed.";
    if (!city) next.city = "Enter the city.";
    setErrors(next);
    if (Object.keys(next).length) return;

    try {
      await api("/admin/zones", { body: { name: area, city, is_active: false } });
      setNote(`${area} added as a draft area.`);
      setOpen(false);
      reload();
    } catch (err) {
      setErrors({ area: err instanceof ApiError ? err.message : "Could not add the area." });
    }
  }

  const columns: Column<ApiZone>[] = [
    { label: "Area", cell: (r) => <span className="font-semibold text-ink">{r.name}</span> },
    { label: "City", cell: (r) => r.city },
    {
      label: "Available",
      cell: (r) => (
        <button
          type="button"
          onClick={() => toggle(r)}
          aria-label={`${r.name}: ${r.is_active ? "available" : "not available"}. Click to change.`}
          className={`rounded-lg px-3 py-1 text-[12.5px] font-semibold ${r.is_active ? "bg-[#e8f7f0] text-[#027a50]" : "bg-[#eef2f8] text-muted"} hover:ring-2 hover:ring-brand/30`}
        >
          {r.is_active ? "Yes" : "No"}
        </button>
      ),
    },
    { label: "Status", cell: (r) => <Pill tone={stateTone[r.is_active ? "Live" : "Draft"]}>{r.is_active ? "Live" : "Draft"}</Pill> },
  ];

  return (
    <>
      <PageHeader
        title="Service Areas"
        text="Where Needora is available"
        back={{ href: "/admin/catalogue", label: "Catalogue" }}
        actions={
          <button
            type="button"
            onClick={() => {
              setErrors({});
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
        {failed && (
          <div className="mb-3">
            <InfoNote tone="red">{failed}</InfoNote>
          </div>
        )}
        {!data ? <LoadNote loading={loading} error={error} /> : <DataTable rows={rows} rowKey={(r) => r.id} columns={columns} />}
      </Card>

      <CatalogueFooter />

      <Modal open={open} onClose={() => setOpen(false)} title="Add area" text="New areas start switched off.">
        <form key={formKey} onSubmit={handleAdd} noValidate className="flex flex-col gap-4">
          <TextField label="Area name" name="area" placeholder="e.g. Arifwala" error={errors.area} />
          <TextField label="City" name="city" defaultValue={rows[0]?.city ?? ""} error={errors.city} />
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
