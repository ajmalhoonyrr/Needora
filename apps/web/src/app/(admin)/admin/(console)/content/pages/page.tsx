"use client";

import { Suspense, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { PageHeader, Card, InfoNote, Pill, Split, buttonClass } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { SelectField, TextArea, TextField } from "@/components/ui/FormFields";
import { api, useAdminData } from "@/lib/admin-api";
import type { ApiFaq, ApiPage } from "@/data/admin-content";
import SectionFooter from "../_components/SectionFooter";
import LoadNote from "../../staff/_components/LoadNote";

// A-49 CMS page & FAQ editor
// ?faq=<id> edits an FAQ, ?page=<slug> edits a policy page, nothing = new FAQ
export default function FaqEditorPage() {
  return (
    <Suspense>
      <Editor />
    </Suspense>
  );
}

function Editor() {
  const params = useSearchParams();
  const faqId = params.get("faq");
  const pageSlug = params.get("page");
  const faqs = useAdminData<{ items: ApiFaq[] }>("/admin/faqs");
  const pages = useAdminData<{ items: ApiPage[] }>(pageSlug ? "/admin/pages" : null);

  const faq = faqs.data?.items.find((f) => f.id === faqId);
  const page = pages.data?.items.find((p) => p.slug === pageSlug);
  const waiting = pageSlug ? !pages.data : faqId ? !faqs.data : false;

  if (waiting) {
    const res = pageSlug ? pages : faqs;
    return (
      <Card>
        <LoadNote loading={res.loading} error={res.error} />
      </Card>
    );
  }

  const topics = [...new Set((faqs.data?.items ?? []).map((f) => f.topic))];
  // key = new form state when switching between records
  return <ArticleForm key={faq?.id ?? page?.slug ?? (faqId || pageSlug ? "missing" : "new")} faq={faq} page={page} topics={topics} onSaved={faqs.reload} />;
}

function ArticleForm({ faq, page, topics, onSaved }: { faq?: ApiFaq; page?: ApiPage; topics: string[]; onSaved: () => Promise<void> }) {
  const router = useRouter();
  const [question, setQuestion] = useState(page?.title ?? faq?.question ?? "");
  const [category, setCategory] = useState(faq?.topic ?? "");
  const [answer, setAnswer] = useState(page?.body ?? faq?.answer ?? "");
  // policies that have their own page on the website
  const sitePages: Record<string, string> = { terms: "/legal/terms", privacy: "/legal/privacy", cancellation: "/legal/cancellation-policy" };
  const preview = page ? sitePages[page.slug] : "/help";
  const published = page ? true : (faq?.is_published ?? false);

  async function publish(reason: string) {
    if (question.trim().length < 3 || answer.trim().length < 3) throw new Error("Write the question and the answer first.");
    if (page) {
      await api(`/admin/pages/${page.slug}`, { method: "PUT", body: { title: question.trim(), body: answer.trim(), reason } });
      return;
    }
    const body = {
      audience: faq?.audience ?? "all",
      topic: category || "General",
      question: question.trim(),
      answer: answer.trim(),
      sort_order: faq?.sort_order ?? 0,
      is_published: true,
    };
    if (faq) {
      await api(`/admin/faqs/${faq.id}`, { method: "PUT", body });
    } else {
      const created = await api<ApiFaq>("/admin/faqs", { body });
      await onSaved();
      router.replace(`/admin/content/pages?faq=${created.id}`);
      return;
    }
    await onSaved();
  }

  async function unpublish() {
    if (!faq) return;
    await api(`/admin/faqs/${faq.id}`, { method: "DELETE" });
    onSaved();
  }

  return (
    <>
      <PageHeader
        title={page ? "Edit Page" : faq ? "Edit FAQ" : "New FAQ"}
        text={page ? "Policy page" : "Help centre article"}
        back={{ href: "/admin/content", label: "Notifications & Content" }}
        actions={
          <>
            {preview && (
              <a href={preview} target="_blank" rel="noreferrer" className={buttonClass("ghost")}>
                Preview
              </a>
            )}
            {faq?.is_published && <ConfirmAction label="Unpublish" variant="danger" title="Hide this article" done="Article hidden" confirmLabel="Unpublish" onConfirm={unpublish} />}
            <ConfirmAction label="Publish" variant="primary" title="Publish this article" done="Article published" confirmLabel="Publish" onConfirm={publish} />
          </>
        }
      />

      <Split side={<InfoNote>{!page ? "Published articles show on the website help page." : preview ? "The website and the app show this text after you publish it." : "The app shows this text after you publish it."}</InfoNote>}>
        <Card title="Article">
          <div className="flex flex-col gap-4">
            <TextField label={page ? "Title" : "Question"} name="question" value={question} onChange={(e) => setQuestion(e.target.value)} />
            <div className="grid gap-4 sm:grid-cols-2">
              {!page && (
                <SelectField label="Category" name="category" placeholder="Choose category" options={topics} value={category} onChange={(e) => setCategory(e.target.value)} />
              )}
              <div className="flex flex-col gap-1.5">
                <span className="text-[13px] font-medium text-ink">Status</span>
                <span className="flex min-h-[50px] items-center">
                  <Pill tone={published ? "green" : "amber"}>{published ? "Published" : "Draft"}</Pill>
                </span>
              </div>
            </div>
          </div>
        </Card>

        <Card title="Answer">
          <TextArea label={page ? "Page text" : "Answer text"} name="answer" rows={page ? 10 : 5} value={answer} onChange={(e) => setAnswer(e.target.value)} />
        </Card>
      </Split>

      <SectionFooter />
    </>
  );
}
