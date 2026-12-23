"use client";

import { useState } from "react";
import { PageHeader, Card, InfoNote, Pill, buttonClass } from "@/components/admin/ui";
import { ConfirmAction, Toggle } from "@/components/admin/interactive";
import { TextField } from "@/components/ui/FormFields";
import { api, label, useAdminData, ApiError } from "@/lib/admin-api";
import { percent, type AiTestResult } from "@/data/admin-ai";
import type { ApiSetting } from "@/data/admin-staff";
import LoadNote from "../../staff/_components/LoadNote";

type Form = { ai_enabled: boolean; ai_llm_enabled: boolean; suggest: string; manual: string; daily: string; words: string };

function problems(form: Form) {
  const suggest = Number(form.suggest);
  const manual = Number(form.manual);
  return {
    suggest: suggest >= 20 && suggest <= 99 ? "" : "Enter 20 to 99.",
    manual: !(manual >= 20 && manual <= 99) ? "Enter 20 to 99." : manual >= suggest ? "Must be lower than the suggest limit." : "",
    daily: /^\d+$/.test(form.daily) && Number(form.daily) >= 1 && Number(form.daily) <= 100 ? "" : "Enter 1 to 100.",
  };
}

// A-33 AI Safety Rules & Thresholds
export default function AiSafetyPage() {
  const { data, loading, error, reload } = useAdminData<{ items: ApiSetting[] }>("/admin/settings", ["settings."]);
  const words = useAdminData<{ items: { risk: string; words: string[] }[] }>("/admin/ai/safety-words", []);
  const [draft, setDraft] = useState<Partial<Form>>({});
  const [text, setText] = useState("");
  const [result, setResult] = useState<AiTestResult | null>(null);
  const [testError, setTestError] = useState("");

  const saved = Object.fromEntries((data?.items ?? []).map((s) => [s.key, s.value]));
  const form: Form = {
    ai_enabled: Boolean(saved.ai_enabled),
    ai_llm_enabled: Boolean(saved.ai_llm_enabled),
    suggest: String(Math.round(Number(saved.ai_suggest_confidence) * 100)),
    manual: String(Math.round(Number(saved.ai_review_confidence) * 100)),
    daily: String(saved.ai_daily_user_limit),
    words: ((saved.ai_extra_danger_words as string[]) ?? []).join(", "),
    ...draft,
  };
  const errors = problems(form);
  const valid = Object.values(errors).every((e) => !e);

  async function save(reason: string) {
    const next: [string, unknown][] = [
      ["ai_enabled", form.ai_enabled],
      ["ai_llm_enabled", form.ai_llm_enabled],
      ["ai_suggest_confidence", Number(form.suggest) / 100],
      ["ai_review_confidence", Number(form.manual) / 100],
      ["ai_daily_user_limit", Number(form.daily)],
      ["ai_extra_danger_words", form.words.split(",").map((w) => w.trim()).filter(Boolean)],
    ];
    const changed = next.filter(([key, value]) => JSON.stringify(value) !== JSON.stringify(saved[key]));
    if (changed.length === 0) throw new Error("Nothing has changed.");
    // both limits moving up: the higher one has to be saved first, moving down: the lower one
    if (Number(form.suggest) / 100 < Number(saved.ai_suggest_confidence)) changed.sort(([a]) => (a === "ai_review_confidence" ? -1 : 0));
    for (const [key, value] of changed) await api(`/admin/settings/${key}`, { method: "PATCH", body: { value, reason } });
    setDraft({});
    await reload();
  }

  async function test(e: React.FormEvent) {
    e.preventDefault();
    setTestError("");
    try {
      setResult(await api<AiTestResult>("/admin/ai/test", { body: { text } }));
    } catch (err) {
      setResult(null);
      setTestError(err instanceof ApiError ? err.message : "Could not run the test.");
    }
  }

  const set = (key: keyof Form) => (e: React.ChangeEvent<HTMLInputElement>) => setDraft({ ...draft, [key]: e.target.value });

  return (
    <>
      <PageHeader
        title="Safety Rules & Limits"
        text="When the AI suggests and when people decide"
        back={{ href: "/admin/ai", label: "Requests & AI Analyses" }}
        actions={
          data && valid ? (
            <ConfirmAction label="Save" variant="primary" title="Save AI rules" done="AI rules saved" onConfirm={save} />
          ) : (
            <button type="button" disabled className={buttonClass("primary")}>
              Save
            </button>
          )
        }
      />

      {!data ? (
        <Card>
          <LoadNote loading={loading} error={error} />
        </Card>
      ) : (
        <div className="grid items-start gap-4 lg:grid-cols-2">
          <Card title="Rules">
            <div className="mb-4 divide-y divide-[#eef2f8]">
              <Toggle label="AI suggestions" text="Off = customers always choose the service. Safety check stays on." checked={form.ai_enabled} onChange={(on) => setDraft({ ...draft, ai_enabled: on })} />
              <Toggle label="Gemini questions" text="Off = fixed questions. Needs a key on the server." checked={form.ai_llm_enabled} onChange={(on) => setDraft({ ...draft, ai_llm_enabled: on })} />
            </div>
            <div className="grid gap-4 sm:grid-cols-2">
              <TextField label="Suggest a category from (%)" name="suggest" inputMode="numeric" value={form.suggest} onChange={set("suggest")} error={errors.suggest} />
              <TextField label="Manual selection below (%)" name="manual" inputMode="numeric" value={form.manual} onChange={set("manual")} error={errors.manual} />
              <TextField label="AI checks per customer a day" name="daily" inputMode="numeric" value={form.daily} onChange={set("daily")} error={errors.daily} />
              <TextField label="Extra danger words" name="words" placeholder="Separate with commas" value={form.words} onChange={set("words")} />
            </div>
          </Card>

          <Card title="Try a text">
            <form onSubmit={test} className="flex items-end gap-2">
              <div className="min-w-0 flex-1">
                <TextField label="Customer text" name="text" dir="auto" minLength={3} required value={text} onChange={(e) => setText(e.target.value)} />
              </div>
              <button type="submit" className={`${buttonClass("ghost")} py-3.5`}>
                Test
              </button>
            </form>
            {testError && (
              <div className="mt-3">
                <InfoNote tone="red">{testError}</InfoNote>
              </div>
            )}
            {result && (
              <div className="mt-4 flex flex-col gap-2 text-[13.5px]">
                {result.emergency && <InfoNote tone="red">Emergency: {result.risk_types.map(label).join(", ")}</InfoNote>}
                {result.guesses.map((g) => (
                  <p key={g.slug} className="flex justify-between rounded-xl bg-canvas px-3.5 py-3">
                    <span className="font-medium text-ink">{g.name}</span>
                    <span className="font-semibold text-brand-ink">{percent(g.confidence)}</span>
                  </p>
                ))}
                <p className="text-muted">{{ SUGGEST: "The customer sees one suggestion.", CHOOSE: "The customer picks from the top two.", MANUAL: "The customer picks from the full list." }[result.decision]}</p>
              </div>
            )}
          </Card>

          <Card title="Built-in danger words" className="lg:col-span-2">
            <ul className="flex flex-col gap-3">
              {(words.data?.items ?? []).map((g) => (
                <li key={g.risk} className="flex flex-col gap-1 text-[13.5px] sm:flex-row sm:gap-3">
                  <span className="w-24 shrink-0">
                    <Pill tone="red">{label(g.risk)}</Pill>
                  </span>
                  <span className="text-muted">{g.words.join(", ")}</span>
                </li>
              ))}
            </ul>
            <div className="mt-4">
              <InfoNote tone="amber">The safety message must be checked by a qualified person before public launch.</InfoNote>
            </div>
          </Card>
        </div>
      )}
    </>
  );
}
