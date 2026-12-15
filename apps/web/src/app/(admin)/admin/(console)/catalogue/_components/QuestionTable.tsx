"use client";

import { useState } from "react";
import { PageHeader, ButtonLink, Card, DataTable, Pill, buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { TextField, SelectField } from "@/components/ui/FormFields";
import { api, useAdminData, ApiError } from "@/lib/admin-api";
import { questionTypes, stateTone, type ApiCategory, type QuestionRow } from "@/data/admin-catalogue";
import LoadNote from "../../staff/_components/LoadNote";
import EditorNav from "./EditorNav";
import SavedNote from "./SavedNote";
import CatalogueFooter from "./CatalogueFooter";

// A-29 question templates of one category, with an "Add question" dialog.
// The backend has no intake question table yet (see backend-gaps.md).
export default function QuestionTable({ category }: { category: ApiCategory }) {
  const slug = category.slug;
  const categoryName = category.name;
  const path = `/admin/categories/${category.id}/questions`;
  const { data, loading, error, reload } = useAdminData<{ items: QuestionRow[] }>(path, ["catalogue."]);
  const rows = data?.items ?? [];
  const [open, setOpen] = useState(false);
  const [errors, setErrors] = useState<{ question?: string; type?: string }>({});
  const [added, setAdded] = useState("");
  const [formKey, setFormKey] = useState(0); // new key = empty form

  async function handleAdd(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const data = new FormData(e.currentTarget);
    const question = String(data.get("question")).trim();
    const type = String(data.get("type"));

    const next: typeof errors = {};
    if (!question) next.question = "Write the question.";
    else if (rows.some((r) => r.question.toLowerCase() === question.toLowerCase())) next.question = "This question is already in the list.";
    if (!type) next.type = "Choose an answer type.";
    setErrors(next);
    if (Object.keys(next).length > 0) return;

    try {
      await api(path, { body: { question, type, required: data.get("required") === "on" } });
      setAdded(`"${question}" added as a draft.`);
      setOpen(false);
      reload();
    } catch (err) {
      setErrors({ question: err instanceof ApiError ? err.message : "Could not add the question." });
    }
  }

  return (
    <>
      <PageHeader
        title="Question Templates"
        text="Questions customers answer per category"
        back={{ href: "/admin/catalogue", label: "Catalogue" }}
        actions={
          <>
            <button
              type="button"
              onClick={() => {
                setErrors({});
                setFormKey(formKey + 1);
                setOpen(true);
              }}
              className={buttonClass("ghost")}
            >
              Add question
            </button>
            <ButtonLink href="/admin/catalogue/publish" variant="primary">
              Review &amp; publish
            </ButtonLink>
          </>
        }
      />
      <EditorNav slug={slug} />

      <Card>
        {added && (
          <div className="mb-3">
            <SavedNote>{added}</SavedNote>
          </div>
        )}
        {!data && <LoadNote loading={loading} error={error} />}
        <DataTable
          rows={rows}
          rowKey={(q) => q.question}
          columns={[
            { label: "Question", cell: (q) => <span className="font-semibold text-ink">{q.question}</span> },
            { label: "Type", cell: (q) => q.type },
            { label: "Required", cell: (q) => (q.required ? "Yes" : "No") },
            { label: "Used in", cell: (q) => q.usedIn },
            { label: "Status", cell: (q) => <Pill tone={stateTone[q.status]}>{q.status}</Pill> },
          ]}
        />
      </Card>

      <CatalogueFooter />

      <Modal open={open} onClose={() => setOpen(false)} title="Add question" text={`Asked to customers in ${categoryName} requests.`}>
        <form key={formKey} onSubmit={handleAdd} noValidate className="flex flex-col gap-4">
          <TextField label="Question" name="question" error={errors.question} />
          <SelectField label="Answer type" name="type" placeholder="Choose type" options={questionTypes} error={errors.type} />
          <label className="flex items-center gap-2 text-[13.5px] text-ink">
            <input type="checkbox" name="required" defaultChecked className="size-4 accent-brand" />
            Required
          </label>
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
