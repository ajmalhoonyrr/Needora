"use client";

import { useState } from "react";
import { Card, buttonClass } from "@/components/admin/ui";
import { TextField, SelectField, TextArea } from "@/components/ui/FormFields";
import { kbCategories, kbStatuses, retrievalChunks, sampleRetrieval, type KnowledgeItem } from "@/data/admin-ai";

// Rough stand-in for vector search: share of query words found in each chunk.
// The real search runs on the AI service with Gemini embeddings.
function retrieve(query: string) {
  const words = query.toLowerCase().split(/\W+/).filter((w) => w.length > 2);
  if (words.length === 0) return [];
  return retrievalChunks
    .map((c) => ({ title: c.title, score: words.filter((w) => c.text.includes(w)).length / words.length }))
    .filter((r) => r.score > 0)
    .sort((a, b) => b.score - a.score)
    .slice(0, 2);
}

export default function KnowledgeEditor({ item }: { item: KnowledgeItem }) {
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [saved, setSaved] = useState("");
  const [query, setQuery] = useState(sampleRetrieval.query);
  const [matches, setMatches] = useState(sampleRetrieval.matches);

  function onSave(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const data = new FormData(e.currentTarget);
    const next: Record<string, string> = {};
    if (String(data.get("title") ?? "").trim().length < 4) next.title = "Give the article a clear title.";
    if (!data.get("category")) next.category = "Choose a category.";
    if (String(data.get("body") ?? "").trim().length < 20) next.body = "Write at least a few sentences.";
    setErrors(next);
    setSaved(Object.keys(next).length ? "" : "Draft saved.");
  }

  function onTest(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setMatches(retrieve(query));
  }

  return (
    <div className="grid items-start gap-4 lg:grid-cols-[minmax(0,1fr)_380px]">
      <Card title="Article">
        <form onSubmit={onSave} noValidate className="flex flex-col gap-4">
          <div className="grid gap-4 sm:grid-cols-2">
            <TextField label="Title" name="title" defaultValue={item.title} placeholder="How to stop a leaking tap" error={errors.title} />
            <TextField label="Tags" name="tags" defaultValue={item.tags} placeholder="tap, leak, washer" />
            <SelectField label="Category" name="category" placeholder="Select category" options={kbCategories} defaultValue={item.category} error={errors.category} />
            <SelectField label="Status" name="status" placeholder="Select status" options={kbStatuses} defaultValue={item.status} />
          </div>
          <TextArea label="Body" name="body" rows={6} defaultValue={item.body} dir="auto" error={errors.body} />
          <div className="flex flex-wrap items-center gap-3">
            <button type="submit" className={buttonClass("ghost")}>
              Save draft
            </button>
            {saved && (
              <p role="status" className="text-[13px] text-[#027a50]">
                {saved}
              </p>
            )}
          </div>
        </form>
      </Card>

      <Card title="Retrieval test">
        <form onSubmit={onTest} className="flex items-end gap-2">
          <div className="min-w-0 flex-1">
            <TextField label="Query" name="query" value={query} onChange={(e) => setQuery(e.target.value)} />
          </div>
          <button type="submit" className={`${buttonClass("ghost")} py-3.5`}>
            Test
          </button>
        </form>
        <p className="mt-4 mb-2 text-[13px] font-semibold text-ink">Top matches</p>
        {matches.length === 0 ? (
          <p className="rounded-xl bg-[#fff4dc] px-3.5 py-3 text-[13px] text-[#985c00]">No item matched this query.</p>
        ) : (
          <ul className="flex flex-col gap-2">
            {matches.map((m) => (
              <li key={m.title} className="flex items-center justify-between gap-3 rounded-xl bg-canvas px-3.5 py-3 text-[13.5px]">
                <span className="font-medium text-ink">{m.title}</span>
                <span className="text-[12.5px] font-semibold text-brand-ink">Match {m.score.toFixed(2)}</span>
              </li>
            ))}
          </ul>
        )}
      </Card>
    </div>
  );
}
