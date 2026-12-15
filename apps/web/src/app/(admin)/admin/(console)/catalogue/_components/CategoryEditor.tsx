"use client";

import { useState } from "react";
import AdminIcon from "@/components/admin/AdminIcon";
import { PageHeader, ButtonLink, Card, InfoNote, Split, buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { TextField, SelectField } from "@/components/ui/FormFields";
import { api, ApiError } from "@/lib/admin-api";
import { categoryState, type ApiCategory } from "@/data/admin-catalogue";
import EditorNav from "./EditorNav";
import SavedNote from "./SavedNote";

// A-25 category details + subcategory list. Saved changes go live straight away.
export default function CategoryEditor({ category, iconOptions, onSaved }: { category: ApiCategory; iconOptions: string[]; onSaved: () => void }) {
  const [errors, setErrors] = useState<{ nameEn?: string; nameUr?: string }>({});
  const [saved, setSaved] = useState(false);
  const [saveError, setSaveError] = useState("");
  const [busy, setBusy] = useState(false);
  const [open, setOpen] = useState(false);
  const [subError, setSubError] = useState("");
  const [formKey, setFormKey] = useState(0); // new key = empty dialog form
  const subs = category.subcategories;

  async function handleSave(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const data = new FormData(e.currentTarget);
    const next: typeof errors = {};
    if (!String(data.get("nameEn")).trim()) next.nameEn = "Enter the English name.";
    if (!String(data.get("nameUr")).trim()) next.nameUr = "Enter the Urdu name. The apps show it in Urdu mode.";
    setErrors(next);
    setSaved(false);
    setSaveError("");
    if (Object.keys(next).length) return;

    setBusy(true);
    try {
      await api(`/admin/categories/${category.id}`, {
        method: "PATCH",
        body: {
          name: String(data.get("nameEn")).trim(),
          name_ur: String(data.get("nameUr")).trim(),
          icon_key: String(data.get("icon")) || category.icon_key,
          is_active: data.get("state") !== "Draft",
          reason: "Category details edited",
        },
      });
      setSaved(true);
      onSaved();
    } catch (err) {
      setSaveError(err instanceof ApiError ? err.message : "Could not save the category.");
    } finally {
      setBusy(false);
    }
  }

  async function handleAdd(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const name = String(new FormData(e.currentTarget).get("subName")).trim();
    if (!name) {
      setSubError("Enter a subcategory name.");
      return;
    }
    if (subs.some((s) => s.name.toLowerCase() === name.toLowerCase())) {
      setSubError("This subcategory already exists.");
      return;
    }
    try {
      await api(`/admin/categories/${category.id}/subcategories`, { body: { name, is_active: true } });
      setOpen(false);
      onSaved();
    } catch (err) {
      setSubError(err instanceof ApiError ? err.message : "Could not add the subcategory.");
    }
  }

  // click on "Active"/"Hidden" switches the subcategory
  async function toggleSub(sub: ApiCategory["subcategories"][number]) {
    setSaveError("");
    try {
      await api(`/admin/subcategories/${sub.id}`, { method: "PATCH", body: { name: sub.name, is_active: !sub.is_active } });
      onSaved();
    } catch (err) {
      setSaveError(err instanceof ApiError ? err.message : "Could not change the subcategory.");
    }
  }

  return (
    <>
      <PageHeader
        title="Category Editor"
        text={category.name}
        back={{ href: "/admin/catalogue", label: "Catalogue" }}
        actions={
          <>
            <ButtonLink href={`/services/${category.slug}`}>Preview</ButtonLink>
            <button type="submit" form="category-form" disabled={busy} className={buttonClass("primary")}>
              Save
            </button>
          </>
        }
      />
      <EditorNav slug={category.slug} />

      <Split side={<InfoNote>Preview shows how customers see this category.</InfoNote>}>
        <Card title="Category details">
          <form id="category-form" onSubmit={handleSave} noValidate className="flex flex-col gap-4">
            <div className="grid gap-4 sm:grid-cols-2">
              <TextField label="Name (EN)" name="nameEn" defaultValue={category.name} error={errors.nameEn} />
              <TextField label="Name (UR)" name="nameUr" lang="ur" dir="rtl" defaultValue={category.name_ur ?? ""} error={errors.nameUr} />
              <SelectField label="Icon" name="icon" placeholder="Choose icon" options={iconOptions} defaultValue={category.icon_key ?? ""} />
              <SelectField label="State" name="state" placeholder="Choose state" options={["Published", "Draft"]} defaultValue={categoryState(category)} />
            </div>
            {saved && <SavedNote>Saved. Live in all apps.</SavedNote>}
            {saveError && <InfoNote tone="red">{saveError}</InfoNote>}
          </form>
        </Card>

        <Card
          title="Subcategories"
          action={
            <button
              type="button"
              onClick={() => {
                setSubError("");
                setFormKey(formKey + 1);
                setOpen(true);
              }}
              className="text-[12.5px] font-semibold text-brand-ink hover:underline"
            >
              Add
            </button>
          }
        >
          {subs.length === 0 && <p className="text-[13.5px] text-muted">No subcategories yet.</p>}
          <ul className="flex flex-col gap-2.5">
            {subs.map((sub) => (
              <li key={sub.id} className="flex items-center gap-3 rounded-xl bg-canvas px-3 py-2.5">
                <span className="flex size-9 shrink-0 items-center justify-center rounded-[10px] bg-brand-soft text-brand">
                  <AdminIcon name="wrench" className="size-[18px]" />
                </span>
                <span>
                  <span className="block text-[13.5px] font-semibold text-ink">{sub.name}</span>
                  <button
                    type="button"
                    onClick={() => toggleSub(sub)}
                    aria-label={`${sub.name} is ${sub.is_active ? "active" : "hidden"}. Click to change.`}
                    className="block text-[12px] text-muted hover:text-brand-ink hover:underline"
                  >
                    {sub.is_active ? "Active" : "Hidden"}
                  </button>
                </span>
              </li>
            ))}
          </ul>
        </Card>
      </Split>

      <Modal open={open} onClose={() => setOpen(false)} title="Add subcategory" text="It goes live in the apps straight away.">
        <form key={formKey} onSubmit={handleAdd} noValidate className="flex flex-col gap-4">
          <TextField label="Name (EN)" name="subName" error={subError} />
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
