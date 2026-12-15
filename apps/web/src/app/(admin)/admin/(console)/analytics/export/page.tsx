"use client";

import { useState } from "react";
import { PageHeader, Card, KeyValues, InfoNote, Split, buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import AdminIcon from "@/components/admin/AdminIcon";
import { SelectField } from "@/components/ui/FormFields";
import { useAdminData, getToken } from "@/lib/admin-api";
import { periods, jobsInPeriod, type AdminJob } from "@/data/admin-jobs";
import SectionFooter from "../../content/_components/SectionFooter";
import AdminLoading from "../../loading";

// only CSV is built by the backend for now
const exportFormats = ["CSV"];

// GET /admin/export/jobs.csv needs the staff token, so fetch it and save the blob ourselves
async function downloadCsv() {
  const res = await fetch(`${process.env.NEXT_PUBLIC_API_BASE_URL ?? ""}/api/v1/admin/export/jobs.csv`, {
    headers: { Authorization: `Bearer ${getToken()}` },
  });
  if (!res.ok) {
    const data = await res.json().catch(() => null);
    throw new Error(data?.error?.message ?? "Export failed. Please try again.");
  }
  const url = URL.createObjectURL(await res.blob());
  const link = document.createElement("a");
  link.href = url;
  link.download = "needora-jobs.csv";
  link.click();
  URL.revokeObjectURL(url);
}

// A-50 Analytics drilldown & report export (+ AM-03 export modal)
export default function ReportDrilldownPage() {
  const [range, setRange] = useState(periods[1]);
  const [format, setFormat] = useState(exportFormats[0]);
  const [open, setOpen] = useState(false);
  const [done, setDone] = useState("");
  const [failed, setFailed] = useState("");
  const { data, error, loading } = useAdminData<{ items: AdminJob[] }>("/admin/jobs?limit=200", ["job."]);

  if (loading) return <AdminLoading />;
  if (!data) return <InfoNote tone="red">{error?.message}</InfoNote>;

  // jobs per area inside the chosen range
  const inRange = jobsInPeriod(data.items, range);
  const counts: Record<string, number> = {};
  inRange.forEach((j) => (counts[j.area ?? "Unknown"] = (counts[j.area ?? "Unknown"] ?? 0) + 1));
  const jobsByArea = Object.entries(counts)
    .map(([area, jobs]) => ({ area, jobs }))
    .sort((a, b) => b.jobs - a.jobs);
  const max = Math.max(1, ...jobsByArea.map((a) => a.jobs));

  async function exportData(e: React.FormEvent) {
    e.preventDefault();
    setOpen(false);
    setDone("");
    setFailed("");
    try {
      await downloadCsv();
      setDone("CSV downloaded with every job (no phone numbers or addresses). The export was added to the audit log.");
    } catch (err) {
      setFailed(err instanceof Error ? err.message : "Export failed. Please try again.");
    }
  }

  return (
    <>
      <PageHeader
        title="Report Drilldown"
        text="Jobs by area and category"
        back={{ href: "/admin/analytics", label: "Analytics & Reports" }}
        actions={
          <button type="button" onClick={() => setOpen(true)} className={buttonClass("primary")}>
            <AdminIcon name="download" className="size-4" />
            Export
          </button>
        }
      />

      {done && (
        <div className="mb-4">
          <InfoNote tone="green">{done}</InfoNote>
        </div>
      )}
      {failed && (
        <div className="mb-4">
          <InfoNote tone="red">{failed}</InfoNote>
        </div>
      )}

      <Split
        side={
          <Card title="Export">
            <KeyValues
              items={[
                { label: "Format", value: format },
                { label: "Range", value: range },
                { label: "Jobs in range", value: inRange.length.toLocaleString("en-US") },
              ]}
            />
          </Card>
        }
      >
        <Card title="Jobs by area" action={<span className="text-[12px] font-medium text-brand-ink">{range}</span>}>
          {jobsByArea.length === 0 && <p className="text-[13px] text-muted">No jobs in this range.</p>}
          <ul className="flex flex-col gap-3.5">
            {jobsByArea.map((a) => (
              <li key={a.area}>
                <div className="mb-1.5 flex justify-between text-[12.5px]">
                  <span className="font-medium text-ink">{a.area}</span>
                  <span className="font-display font-semibold text-ink">{a.jobs.toLocaleString("en-US")}</span>
                </div>
                <div className="h-2.5 rounded-full bg-[#eef2f8]">
                  <div className="h-2.5 rounded-full bg-[linear-gradient(90deg,#0062f0,#0a8fe0)]" style={{ width: `${(a.jobs / max) * 100}%` }} />
                </div>
              </li>
            ))}
          </ul>
        </Card>
      </Split>

      <SectionFooter />

      {/* AM-03 Export data */}
      <Modal open={open} onClose={() => setOpen(false)} title="Export data" text="Choose the range and format. Exports are logged.">
        <form noValidate onSubmit={exportData} className="flex flex-col gap-4">
          <SelectField label="Date range" name="range" placeholder="Choose range" options={periods} value={range} onChange={(e) => setRange(e.target.value || periods[1])} />
          <SelectField label="Format" name="format" placeholder="Choose format" options={exportFormats} value={format} onChange={(e) => setFormat(e.target.value || "CSV")} />
          <div className="mt-1 flex justify-end gap-2.5">
            <button type="button" onClick={() => setOpen(false)} className={buttonClass("ghost")}>
              Cancel
            </button>
            <button type="submit" className={buttonClass("primary")}>
              Export
            </button>
          </div>
        </form>
      </Modal>
    </>
  );
}
