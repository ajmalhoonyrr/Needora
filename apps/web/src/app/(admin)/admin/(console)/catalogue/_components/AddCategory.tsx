"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { TextField } from "@/components/ui/FormFields";
import { api, ApiError } from "@/lib/admin-api";

type Errors = { name?: string; fee?: string };

// "Add category" button of the catalogue. The new category starts hidden, the editor opens next.
export default function AddCategory() {
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [errors, setErrors] = useState<Errors>({});
  const [saving, setSaving] = useState(false);

  async function handleAdd(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = new FormData(e.currentTarget);
    const name = String(form.get("name")).trim();
    const fee = Number(form.get("fee"));
    const next: Errors = {};
    if (name.length < 2) next.name = "Enter the category name.";
    if (!Number.isInteger(fee) || fee < 0 || fee > 100000) next.fee = "Enter a fee from 0 to 100,000.";
    setErrors(next);
    if (Object.keys(next).length) return;

    setSaving(true);
    try {
      const created = await api<{ slug: string }>("/admin/categories", {
        body: { name, name_ur: String(form.get("name_ur")).trim() || null, visit_fee: fee },
      });
      router.push(`/admin/catalogue/${created.slug}`);
    } catch (err) {
      setErrors({ name: err instanceof ApiError ? err.message : "Could not add the category." });
      setSaving(false);
    }
  }

  return (
    <>
      <button
        type="button"
        onClick={() => {
          setErrors({});
          setOpen(true);
        }}
        className={buttonClass("primary")}
      >
        Add category
      </button>
      <Modal open={open} onClose={() => setOpen(false)} title="Add category" text="Customers see it after you add the details and set it to Published.">
        <form onSubmit={handleAdd} noValidate className="flex flex-col gap-4">
          <TextField label="Name (EN)" name="name" placeholder="e.g. Glass work" error={errors.name} />
          <TextField label="Name (UR)" name="name_ur" />
          <TextField label="Visit fee (Rs)" name="fee" type="number" min={0} defaultValue="500" error={errors.fee} />
          <div className="flex justify-end gap-2.5">
            <button type="button" onClick={() => setOpen(false)} className={buttonClass("ghost")}>
              Cancel
            </button>
            <button type="submit" disabled={saving} className={buttonClass("primary")}>
              {saving ? "Adding..." : "Add"}
            </button>
          </div>
        </form>
      </Modal>
    </>
  );
}
