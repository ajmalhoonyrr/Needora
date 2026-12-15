"use client";

import { useState } from "react";
import { PageHeader, ButtonLink, Card, ProgressRow, InfoNote } from "@/components/admin/ui";
import { useAdminData } from "@/lib/admin-api";
import type { Tone } from "@/data/admin";
import { periods, jobBars, jobsInPeriod, type AdminJob } from "@/data/admin-jobs";
import SectionFooter from "../content/_components/SectionFooter";
import AdminLoading from "../loading";

const shareTones: Tone[] = ["blue", "green", "amber", "red"];

// percent of jobs per group, biggest first
function shares(jobs: AdminJob[], key: (j: AdminJob) => string) {
  const counts: Record<string, number> = {};
  jobs.forEach((j) => (counts[key(j)] = (counts[key(j)] ?? 0) + 1));
  return Object.entries(counts)
    .sort((a, b) => b[1] - a[1])
    .slice(0, 6)
    .map(([name, n], i) => ({ label: name, percent: Math.round((n / jobs.length) * 100), tone: shareTones[i % shareTones.length] }));
}

const chipClass = (on: boolean) =>
  `rounded-xl px-4 py-2.5 text-[13px] font-medium whitespace-nowrap transition ${
    on ? "bg-brand text-white" : "border-[1.5px] border-[#d5deef] bg-white text-ink hover:border-brand/40"
  }`;

// A-17 Analytics & Reports
export default function AnalyticsPage() {
  const [period, setPeriod] = useState(periods[1]);
  const [compare, setCompare] = useState(false);
  const [groupBy, setGroupBy] = useState<"area" | "category">("category");

  const { data, error, loading } = useAdminData<{ items: AdminJob[] }>("/admin/jobs?limit=200", ["job."]);

  if (loading) return <AdminLoading />;
  if (!data) return <InfoNote tone="red">{error?.message}</InfoNote>;

  const current = jobBars(data.items, period);
  const previous = jobBars(data.items, period, 1);
  const weeklyJobs = current.map((w, i) => ({ ...w, previous: previous[i].count }));
  const max = Math.max(1, ...weeklyJobs.map((w) => Math.max(w.count, w.previous)));
  const inPeriod = jobsInPeriod(data.items, period);
  const rows = groupBy === "area" ? shares(inPeriod, (j) => j.area ?? "Unknown") : shares(inPeriod, (j) => j.category.name);

  return (
    <>
      <PageHeader
        title="Analytics & Reports"
        text="Business performance"
        actions={
          <ButtonLink href="/admin/analytics/export" variant="primary" icon="download">
            Export report
          </ButtonLink>
        }
      />

      <div className="mb-4 flex flex-wrap gap-2">
        <label className="flex items-center gap-1.5 rounded-xl border-[1.5px] border-[#d5deef] bg-white pl-4 text-[13px] font-medium text-ink focus-within:border-brand">
          Date range:
          <select value={period} onChange={(e) => setPeriod(e.target.value)} className="cursor-pointer bg-transparent py-2.5 pr-3 font-semibold outline-none">
            {periods.map((p) => (
              <option key={p}>{p}</option>
            ))}
          </select>
        </label>
        <button type="button" aria-pressed={compare} onClick={() => setCompare(!compare)} className={chipClass(compare)}>
          Compare periods
        </button>
        <button type="button" aria-pressed={groupBy === "area"} onClick={() => setGroupBy("area")} className={chipClass(groupBy === "area")}>
          By area
        </button>
        <button type="button" aria-pressed={groupBy === "category"} onClick={() => setGroupBy("category")} className={chipClass(groupBy === "category")}>
          By category
        </button>
      </div>

      <div className="grid gap-4 xl:grid-cols-[minmax(0,1fr)_389px]">
        <Card title="Jobs created" action={<span className="text-[12px] font-medium text-brand-ink">{period}</span>}>
          <ul className="flex h-[220px] items-end justify-between gap-1.5 sm:gap-2" aria-label="Jobs created per period">
            {weeklyJobs.map((w, i) => (
              <li key={w.week} className="group flex flex-1 flex-col items-center gap-1.5">
                <span className="text-[11px] font-semibold text-ink opacity-0 transition group-hover:opacity-100">{w.count}</span>
                <span className="flex w-full items-end justify-center gap-0.5">
                  {compare && (
                    <span
                      aria-label={`${w.week} previous period: ${w.previous} jobs`}
                      className="w-full max-w-[12px] rounded-[5px] bg-[#cfd8e6]"
                      style={{ height: `${(w.previous / max) * 160}px` }}
                    />
                  )}
                  <span
                    aria-label={`${w.week}: ${w.count} jobs`}
                    className={`w-full rounded-[7px] ${compare ? "max-w-[12px]" : "max-w-[26px]"} ${
                      i === weeklyJobs.length - 1 ? "bg-[linear-gradient(180deg,#0a8fe0,#0062f0)]" : "bg-[#d5e4fa] group-hover:bg-[#b9d2f7]"
                    }`}
                    style={{ height: `${Math.max(4, (w.count / max) * 160)}px` }}
                  />
                </span>
                <span className="text-[10.5px] font-medium text-muted">{w.week}</span>
              </li>
            ))}
          </ul>
          {compare && <p className="mt-3 text-[12px] text-muted">Grey bars show the previous period.</p>}
        </Card>

        <Card title={groupBy === "area" ? "Share by area" : "Share by category"}>
          <div className="flex flex-col gap-3.5">
            {rows.map((s) => (
              <ProgressRow key={s.label} label={s.label} percent={s.percent} tone={s.tone} />
            ))}
            {rows.length === 0 && <p className="text-[13px] text-muted">No jobs in this period.</p>}
          </div>
        </Card>
      </div>

      <SectionFooter />
    </>
  );
}
