"use client";

import { useState } from "react";
import { PageHeader, Card, DataTable, Pill, StatCard, ActivityList, InfoNote, buttonClass } from "@/components/admin/ui";
import { SelectField } from "@/components/ui/FormFields";
import { api, useAdminData, ApiError } from "@/lib/admin-api";
import { matchingLinks } from "@/data/admin";
import { settingActivity, type AdminJob, type AuditRow, type Candidate } from "@/data/admin-jobs";
import AdminLoading from "../../loading";

// A-46 Matching simulation & explainability: who would the current settings send a job to?
export default function MatchingSimulatePage() {
  const jobs = useAdminData<{ items: AdminJob[] }>("/admin/jobs?limit=50", ["job."]);
  const audit = useAdminData<{ items: AuditRow[] }>("/admin/audit?target_type=setting&limit=4", ["settings."]);
  const [picked, setPicked] = useState("");
  const [result, setResult] = useState<Candidate[] | null>(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  if (jobs.loading) return <AdminLoading />;
  if (!jobs.data) return <InfoNote tone="red">{jobs.error?.message}</InfoNote>;

  const options = jobs.data.items.map((j) => `${j.code} · ${j.category.name}`);

  async function run() {
    const job = jobs.data?.items.find((j) => `${j.code} · ${j.category.name}` === picked);
    if (!job) {
      setError("Choose a job to simulate.");
      return;
    }
    setBusy(true);
    setError("");
    try {
      const res = await api<{ items: Candidate[] }>("/admin/matching/simulate", { body: { job_id: job.id } });
      setResult(res.items);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Simulation failed. Please try again.");
    } finally {
      setBusy(false);
    }
  }

  const rows = result ?? [];
  const top = rows[0];

  return (
    <>
      <PageHeader
        title="Matching Simulation"
        text="See who the live settings would pick for a job"
        back={{ href: "/admin/matching", label: "Matching" }}
        actions={
          <button type="button" onClick={run} disabled={busy} className={buttonClass("primary")}>
            Run simulation
          </button>
        }
      />

      <div className="mb-4 max-w-md">
        <SelectField
          label="Job"
          name="job"
          placeholder="Choose a recent job"
          options={options}
          value={picked}
          onChange={(e) => setPicked(e.target.value)}
          error={error}
        />
      </div>

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        <StatCard label="Candidates" value={result ? String(rows.length) : "-"} icon="users" />
        <StatCard label="Online now" value={result ? String(rows.filter((r) => r.is_online).length) : "-"} icon="bell" tone="green" />
        <StatCard label="Top pick" value={top ? top.name : "-"} note={top?.score != null ? `Score ${Math.round(top.score)}` : undefined} icon="shuffle" tone="green" />
      </div>

      <Card title="Ranked professionals" className="mb-4">
        <DataTable
          rows={rows}
          rowKey={(r) => r.id}
          emptyTitle={result ? "No match" : "No simulation yet"}
          empty={result ? "No professional covers this job's category and area." : "Choose a job and run the simulation."}
          columns={[
            { label: "Professional", cell: (r) => <span className="font-semibold text-ink">{r.name}</span> },
            { label: "Distance", cell: (r) => (r.distance_km == null ? "-" : `${r.distance_km} km`) },
            { label: "Score", cell: (r) => (r.score == null ? "-" : Math.round(r.score)) },
            { label: "Status", cell: (r) => <Pill tone={r.is_online ? "green" : "amber"}>{r.is_online ? "Online" : "Offline"}</Pill> },
          ]}
        />
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={settingActivity(audit.data?.items)} />
        </Card>
        <Card title="Related records">
          <ActivityList items={matchingLinks} />
        </Card>
      </div>
    </>
  );
}
