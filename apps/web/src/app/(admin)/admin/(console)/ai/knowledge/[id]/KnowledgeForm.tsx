"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { Card, InfoNote, buttonClass } from "@/components/admin/ui";
import { TextField, SelectField, TextArea } from "@/components/ui/FormFields";
import { api, label, ApiError } from "@/lib/admin-api";
import type { AiTestResult, KnowledgeItem } from "@/data/admin-ai";
import type { ApiCategory } from "@/data/admin-catalogue";

const languages: Record<string, string> = { English: "en", Urdu: "ur", "Roman Urdu": "roman" };
const statuses = ["Draft", "Published", "Retired"];
const ALL = "All services";

export default function KnowledgeForm({ item, categories }: { item: KnowledgeItem | null; categories: ApiCategory[] }) {
  const router = useRouter();
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [message, setMessage] = useState<{ ok: boolean; text: string } | null>(null);
  const [query, setQuery] = useState("");
  const [matches, setMatches] = useState<AiTestResult["knowledge"] | null>(null);
  const [testError, setTestError] = useState("");

  async function onSave(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const data = new FormData(e.currentTarget);
    const get = (key: string) => String(data.get(key) ?? "").trim();
    const next: Record<string, string> = {};
    if (get("title").length < 4) next.title = "Give the item a clear title.";
    if (get("body").length < 20) next.body = "Write at least one full sentence.";
    setErrors(next);
    setMessage(null);
    if (Object.keys(next).length) return;

    const body = {
      title: get("title"),
      body: get("body"),
      tags: get("tags"),
      source: get("source"),
      category_id: categories.find((c) => c.name === get("category"))?.id ?? null,
      language: languages[get("language")] ?? "en",
      status: get("status").toUpperCase() || "DRAFT",
    };
    try {
      const saved = await api<KnowledgeItem>(item ? `/admin/ai/knowledge/${item.id}` : "/admin/ai/knowledge", { method: item ? "PUT" : "POST", body });
      setMessage({ ok: true, text: "Saved." });
      if (!item) router.replace(`/admin/ai/knowledge/${saved.id}`);
    } catch (err) {
      setMessage({ ok: false, text: err instanceof ApiError ? err.message : "Could not save the item." });
    }
  }

  async function onTest(e: React.FormEvent) {
    e.preventDefault();
    setTestError("");
    try {
      setMatches((await api<AiTestResult>("/admin/ai/test", { body: { text: query } })).knowledge);
    } catch (err) {
      setMatches(null);
      setTestError(err instanceof ApiError ? err.message : "Could not run the search.");
    }
  }

  return (
    <div className="grid items-start gap-4 lg:grid-cols-[minmax(0,1fr)_380px]">
      <Card title="Item">
        <form onSubmit={onSave} noValidate className="flex flex-col gap-4">
          <div className="grid gap-4 sm:grid-cols-2">
            <TextField label="Title" name="title" maxLength={120} defaultValue={item?.title} error={errors.title} />
            <TextField label="Tags" name="tags" maxLength={200} defaultValue={item?.tags} placeholder="Separate with commas" />
            <SelectField label="Category" name="category" placeholder="Select category" options={[ALL, ...categories.map((c) => c.name)]} defaultValue={item?.category ?? ALL} />
            <SelectField label="Language" name="language" placeholder="Select language" options={Object.keys(languages)} defaultValue={Object.keys(languages).find((l) => languages[l] === item?.language) ?? "English"} />
            <TextField label="Source" name="source" maxLength={200} defaultValue={item?.source} placeholder="Who or what this comes from" />
            <SelectField label="Status" name="status" placeholder="Select status" options={statuses} defaultValue={item ? label(item.status) : "Draft"} />
          </div>
          <TextArea label="Text" name="body" rows={7} maxLength={5000} dir="auto" defaultValue={item?.body} error={errors.body} />
          <InfoNote>Only published items are used. Do not write prices or repair steps for customers.</InfoNote>
          <div className="flex flex-wrap items-center gap-3">
            <button type="submit" className={buttonClass("primary")}>
              Save
            </button>
            {message && (
              <p role="status" className={`text-[13px] ${message.ok ? "text-[#027a50]" : "text-[#b42318]"}`}>
                {message.text}
              </p>
            )}
          </div>
        </form>
      </Card>

      <Card title="Search test">
        <form onSubmit={onTest} className="flex items-end gap-2">
          <div className="min-w-0 flex-1">
            <TextField label="Customer text" name="query" dir="auto" required minLength={3} value={query} onChange={(e) => setQuery(e.target.value)} />
          </div>
          <button type="submit" className={`${buttonClass("ghost")} py-3.5`}>
            Test
          </button>
        </form>
        {testError && <p className="mt-3 text-[13px] text-[#b42318]">{testError}</p>}
        {matches?.length === 0 && <p className="mt-3 text-[13px] text-muted">No published item matches this text.</p>}
        <ul className="mt-3 flex flex-col gap-2">
          {matches?.map((m) => (
            <li key={m.id} className="flex items-center justify-between gap-3 rounded-xl bg-canvas px-3.5 py-3 text-[13.5px]">
              <span className="font-medium text-ink">{m.title}</span>
              <span className="text-[12.5px] font-semibold text-brand-ink">{m.score.toFixed(2)}</span>
            </li>
          ))}
        </ul>
      </Card>
    </div>
  );
}
