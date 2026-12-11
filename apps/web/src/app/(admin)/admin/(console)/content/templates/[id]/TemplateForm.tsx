"use client";

import { useState } from "react";
import { Card, InfoNote } from "@/components/admin/ui";
import { TextField, TextArea } from "@/components/ui/FormFields";
import type { Template } from "@/data/admin-content";

type Errors = { titleEn?: string; bodyEn?: string };

export default function TemplateForm({ template }: { template: Template }) {
  const [titleEn, setTitleEn] = useState(template.titleEn);
  const [bodyEn, setBodyEn] = useState(template.bodyEn);
  const [titleUr, setTitleUr] = useState(template.titleUr);
  const [errors, setErrors] = useState<Errors>({});
  const [saved, setSaved] = useState(false);

  function save(e: React.FormEvent) {
    e.preventDefault();
    const next: Errors = {};
    if (!titleEn.trim()) next.titleEn = "Enter a title.";
    if (!bodyEn.trim()) next.bodyEn = "Enter the message body.";
    setErrors(next);
    setSaved(Object.keys(next).length === 0);
  }

  return (
    <form id="template-form" noValidate onSubmit={save}>
      <Card>
        <div className="flex flex-col gap-4">
          {saved && <InfoNote tone="green">Template saved as a new draft version.</InfoNote>}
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
