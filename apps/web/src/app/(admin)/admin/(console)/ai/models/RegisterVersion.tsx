"use client";

import { useState } from "react";
import { buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { TextField, SelectField } from "@/components/ui/FormFields";
import { registry } from "@/data/admin-ai";

// Adds a new prompt version as a draft. Gemini keys are set on the server, never here.
export default function RegisterVersion() {
  const [open, setOpen] = useState(false);
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [saved, setSaved] = useState("");

  function onSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const data = new FormData(e.currentTarget);
    const next: Record<string, string> = {};
    if (!data.get("name")) next.name = "Choose which prompt this version is for.";
    if (!/^v\d+(\.\d+)?$/.test(String(data.get("version") ?? "").trim())) next.version = "Use a version like v3.3.";
    setErrors(next);
    if (Object.keys(next).length) return;

    setSaved(`${data.get("name")} ${data.get("version")} saved as draft.`);
    setOpen(false);
  }

  return (
    <>
      {saved && (
        <p role="status" className="text-[12.5px] text-[#027a50]">
          {saved}
        </p>
      )}
      <button type="button" onClick={() => setOpen(true)} className={buttonClass("primary")}>
        Add prompt version
      </button>
      <Modal open={open} onClose={() => setOpen(false)} title="Add prompt version" text="New versions start as drafts until they are tested.">
        <form onSubmit={onSubmit} noValidate className="flex flex-col gap-4">
          <SelectField label="Name" name="name" placeholder="Select a prompt" options={registry.map((r) => r.name)} error={errors.name} />
          <TextField label="Version" name="version" placeholder="v3.3" error={errors.version} />
          <div className="flex justify-end gap-2.5">
            <button type="button" onClick={() => setOpen(false)} className={buttonClass("ghost")}>
              Cancel
            </button>
            <button type="submit" className={buttonClass("primary")}>
              Save draft
            </button>
          </div>
        </form>
      </Modal>
    </>
  );
}
