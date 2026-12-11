"use client";

import { useState } from "react";
import { PageHeader, Card, KeyValues, InfoNote, Split, buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import AdminIcon from "@/components/admin/AdminIcon";
import { SelectField } from "@/components/ui/FormFields";
import { periods, jobsByArea, exportFormats } from "@/data/admin-content";
import SectionFooter from "../../content/_components/SectionFooter";

const totalRows = jobsByArea.reduce((sum, a) => sum + a.jobs, 0);

function downloadCsv() {
  const lines = ["Area,Jobs", ...jobsByArea.map((a) => `${a.area},${a.jobs}`)];
  const url = URL.createObjectURL(new Blob([lines.join("\n")], { type: "text/csv" }));
  const link = document.createElement("a");
  link.href = url;
  link.download = "needora-jobs-by-area.csv";
  link.click();
  URL.revokeObjectURL(url);
}

// A-50 Analytics drilldown & report export (+ AM-03 export modal)
export default function ReportDrilldownPage() {
  const [range, setRange] = useState(periods[1]);
  const [format, setFormat] = useState(exportFormats[0]);
  const [open, setOpen] = useState(false);
  const [done, setDone] = useState("");
  const max = Math.max(...jobsByArea.map((a) => a.jobs));

  function exportData(e: React.FormEvent) {
    e.preventDefault();
    setOpen(false);
    if (format === "CSV") downloadCsv();
    setDone(format === "CSV" ? "CSV downloaded. The export was added to the audit log." : "PDF export started. The export was added to the audit log.");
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

      <Split
        side={
          <Card title="Export">
            <KeyValues
              items={[
                { label: "Format", value: format },
                { label: "Range", value: range },
                { label: "Rows", value: totalRows.toLocaleString("en-US") },
              ]}
            />
          </Card>
        }
      >
        <Card title="Jobs by area" action={<span className="text-[12px] font-medium text-brand-ink">{range}</span>}>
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
