"use client";

import { useState } from "react";
import { Card, InfoNote } from "@/components/admin/ui";
import { TextField, TextArea } from "@/components/ui/FormFields";
import { api, ApiError } from "@/lib/admin-api";
import type { Template } from "@/data/admin-content";

type Errors = { titleEn?: string; bodyEn?: string };

export default function TemplateForm({ template, onSaved }: { template: Template; onSaved: () => void }) {
  const [titleEn, setTitleEn] = useState(template.title);
  const [bodyEn, setBodyEn] = useState(template.body);
  // Urdu title is not stored by the backend yet (see backend-gaps.md)
  const [titleUr, setTitleUr] = useState("");
  const [errors, setErrors] = useState<Errors>({});
  const [saved, setSaved] = useState(false);
  const [saveError, setSaveError] = useState("");

  async function save(e: React.FormEvent) {
    e.preventDefault();
    const next: Errors = {};
    if (!titleEn.trim()) next.titleEn = "Enter a title.";
    if (!bodyEn.trim()) next.bodyEn = "Enter the message body.";
    setErrors(next);
    setSaveError("");
    if (Object.keys(next).length) return;
    try {
      await api(`/admin/templates/${template.key}`, { method: "PUT", body: { title: titleEn.trim(), body: bodyEn.trim(), is_active: template.is_active } });
      setSaved(true);
      onSaved();
    } catch (err) {
      setSaveError(err instanceof ApiError ? err.message : "Could not save the template.");
    }
  }

  return (
    <form id="template-form" noValidate onSubmit={save}>
      <Card>
        <div className="flex flex-col gap-4">
          {saved && <InfoNote tone="green">Template saved.</InfoNote>}
          {saveError && <InfoNote tone="red">{saveError}</InfoNote>}
          <TextField
            label="Title (EN)"
            name="title-en"
            value={titleEn}
            error={errors.titleEn}
            onChange={(e) => {
              setTitleEn(e.target.value);
              setSaved(false);
            }}
          />
          <TextArea
            label="Body (EN)"
            name="body-en"
            rows={3}
            value={bodyEn}
            error={errors.bodyEn}
            onChange={(e) => {
              setBodyEn(e.target.value);
              setSaved(false);
            }}
          />
          <TextField
            label="Title (UR)"
            name="title-ur"
            dir="rtl"
            placeholder="اردو عنوان لکھیں"
            value={titleUr}
            onChange={(e) => {
              setTitleUr(e.target.value);
              setSaved(false);
            }}
          />
        </div>
      </Card>
    </form>
  );
}
