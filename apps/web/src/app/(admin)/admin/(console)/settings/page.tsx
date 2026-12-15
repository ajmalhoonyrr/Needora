"use client";

import { useState } from "react";
import { PageHeader, Card, Split } from "@/components/admin/ui";
import { ConfirmAction, Toggle } from "@/components/admin/interactive";
import { TextField } from "@/components/ui/FormFields";
import { api, useAdminData } from "@/lib/admin-api";
import { generalFields, settingSwitches, type ApiSetting } from "@/data/admin-staff";
import BottomCards from "../staff/_components/BottomCards";
import LoadNote from "../staff/_components/LoadNote";

// A-19 System Settings
export default function SettingsPage() {
  const { data, loading, error, reload } = useAdminData<{ items: ApiSetting[] }>("/admin/settings", ["settings."]);
  // edits not saved yet, by key
  const [draft, setDraft] = useState<Record<string, unknown>>({});

  const saved: Record<string, unknown> = {};
  for (const s of data?.items ?? []) saved[s.key] = s.value;
  const value = (key: string) => (key in draft ? draft[key] : saved[key]);

  async function saveAll(reason: string) {
    const changed = Object.keys(draft).filter((key) => draft[key] !== saved[key]);
    if (changed.length === 0) throw new Error("Nothing has changed.");
    for (const key of changed) {
      await api(`/admin/settings/${key}`, { method: "PATCH", body: { value: draft[key], reason } });
    }
    setDraft({});
    await reload();
  }

  return (
    <>
      <PageHeader
        title="System Settings"
        text="Platform-wide configuration"
        actions={<ConfirmAction label="Save changes" variant="primary" title="Save system settings" done="Settings saved" confirmLabel="Save" onConfirm={saveAll} />}
      />

      {!data ? (
        <Card>
          <LoadNote loading={loading} error={error} />
        </Card>
      ) : (
        <Split
          side={
            <Card title="Switches">
              <div className="divide-y divide-[#eef2f8]">
                {settingSwitches.map((s) => (
                  <Toggle key={s.key} label={s.label} text={s.text} checked={Boolean(value(s.key))} onChange={(on) => setDraft({ ...draft, [s.key]: on })} />
                ))}
              </div>
            </Card>
          }
        >
          <Card title="General">
            <div className="grid gap-4 sm:grid-cols-2">
              {generalFields.map((f) => (
                <TextField
                  key={f.key}
                  label={f.label}
                  name={f.key}
                  type={f.type}
                  value={String(value(f.key) ?? "")}
                  onChange={(e) => setDraft({ ...draft, [f.key]: f.type === "number" ? Number(e.target.value) : e.target.value })}
                />
              ))}
            </div>
          </Card>
        </Split>
      )}

      <BottomCards />
    </>
  );
}
