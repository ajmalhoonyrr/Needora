"use client";

import { useState } from "react";
import { PageHeader, Card, InfoNote, Pill, Split, buttonClass } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { SelectField, TextArea, TextField } from "@/components/ui/FormFields";
import { faqDraft } from "@/data/admin-content";
import { topics } from "@/data/help";
import SectionFooter from "../_components/SectionFooter";

// A-49 CMS page & FAQ editor
export default function FaqEditorPage() {
  const [question, setQuestion] = useState(faqDraft.question);
  const [category, setCategory] = useState(faqDraft.category);
  const [answer, setAnswer] = useState(faqDraft.answer);

  return (
    <>
      <PageHeader
        title="Edit FAQ"
        text="Help centre article"
        back={{ href: "/admin/content", label: "Notifications & Content" }}
        actions={
          <>
            <a href={`/help/${faqDraft.slug}`} target="_blank" rel="noreferrer" className={buttonClass("ghost")}>
              Preview
            </a>
            <ConfirmAction label="Publish" variant="primary" title="Publish this article" done="Article published" confirmLabel="Publish" />
          </>
        }
      />

      <Split side={<InfoNote>Changes appear on the website after publish.</InfoNote>}>
        <Card title="Article">
          <div className="flex flex-col gap-4">
            <TextField label="Question" name="question" value={question} onChange={(e) => setQuestion(e.target.value)} />
            <div className="grid gap-4 sm:grid-cols-2">
              <SelectField
                label="Category"
                name="category"
                placeholder="Choose category"
                options={topics.map((t) => t.name)}
                value={category}
                onChange={(e) => setCategory(e.target.value)}
              />
              <div className="flex flex-col gap-1.5">
                <span className="text-[13px] font-medium text-ink">Status</span>
                <span className="flex min-h-[50px] items-center">
                  <Pill tone="amber">{faqDraft.status}</Pill>
                </span>
              </div>
            </div>
          </div>
        </Card>

        <Card title="Answer">
          <TextArea label="Answer text" name="answer" rows={5} value={answer} onChange={(e) => setAnswer(e.target.value)} />
        </Card>
      </Split>

      <SectionFooter />
    </>
  );
}
