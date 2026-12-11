"use client";

import { useState } from "react";
import AdminIcon from "@/components/admin/AdminIcon";
import { PageHeader, ButtonLink, Card, InfoNote, Split, buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { TextField, SelectField } from "@/components/ui/FormFields";
import { iconOptions, type AdminCategory } from "@/data/admin-catalogue";
import EditorNav from "./EditorNav";
import SavedNote from "./SavedNote";

// A-25 category details + subcategory list. Saves into the draft version only.
export default function CategoryEditor({ category }: { category: AdminCategory }) {
  const [errors, setErrors] = useState<{ nameEn?: string; nameUr?: string }>({});
  const [saved, setSaved] = useState(false);
  const [subs, setSubs] = useState(category.subcategories);
  const [open, setOpen] = useState(false);
  const [subError, setSubError] = useState("");
  const [formKey, setFormKey] = useState(0); // new key = empty dialog form

  function handleSave(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const data = new FormData(e.currentTarget);
    const next: typeof errors = {};
    if (!String(data.get("nameEn")).trim()) next.nameEn = "Enter the English name.";
    if (!String(data.get("nameUr")).trim()) next.nameUr = "Enter the Urdu name. The apps show it in Urdu mode.";
    setErrors(next);
    setSaved(Object.keys(next).length === 0);
  }

  function handleAdd(e: React.FormEvent<HTMLFormElement>) {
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
    setSubs([...subs, { name, services: 0 }]);
    setOpen(false);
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
            <button type="submit" form="category-form" className={buttonClass("primary")}>
              Save draft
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
              <TextField label="Name (UR)" name="nameUr" lang="ur" dir="rtl" defaultValue={category.urdu} error={errors.nameUr} />
              <SelectField label="Icon" name="icon" placeholder="Choose icon" options={iconOptions} defaultValue={category.icon} />
              <SelectField label="State" name="state" placeholder="Choose state" options={["Published", "Draft"]} defaultValue={category.state} />
            </div>
            {saved && <SavedNote>Draft saved to v12.</SavedNote>}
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
          <ul className="flex flex-col gap-2.5">
            {subs.map((sub) => (
              <li key={sub.name} className="flex items-center gap-3 rounded-xl bg-canvas px-3 py-2.5">
                <span className="flex size-9 shrink-0 items-center justify-center rounded-[10px] bg-brand-soft text-brand">
                  <AdminIcon name="wrench" className="size-[18px]" />
                </span>
                <span>
                  <span className="block text-[13.5px] font-semibold text-ink">{sub.name}</span>
                  <span className="block text-[12px] text-muted">{sub.services} services</span>
                </span>
              </li>
            ))}
          </ul>
        </Card>
      </Split>

      <Modal open={open} onClose={() => setOpen(false)} title="Add subcategory" text="It is saved to the draft and goes live after publish approval.">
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
