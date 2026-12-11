"use client";

import { useState } from "react";
import { PageHeader, Card, CardLink, Pill, buttonClass, Split } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { staffUser } from "@/data/admin";
import type { VerificationCase } from "@/data/admin-pros";

// A-22 body. Lives in one client component so the header "Zoom" button can control the viewer.
// The real file will come from a signed URL; for now we draw a placeholder document.
export default function EvidenceWorkspace({ item }: { item: VerificationCase }) {
  const [index, setIndex] = useState(0);
  const [zoomed, setZoomed] = useState(false);
  const doc = item.checklist[index];

  return (
    <>
      <PageHeader
        title="Evidence Viewer"
        text={`${item.applicant} · ${item.category} application`}
        back={{ href: "/admin/verification", label: "Verification Queue" }}
        actions={
          <>
            <button type="button" aria-pressed={zoomed} onClick={() => setZoomed(!zoomed)} className={buttonClass("ghost")}>
              {zoomed ? "Zoom out" : "Zoom"}
            </button>
            <ConfirmAction label="Mark verified" variant="primary" title={`Mark ${doc.document} verified`} done={`${doc.document} marked verified`} />
          </>
        }
      />

      <div className="mb-4">
        <Split
          side={
            <Card title="Checklist" action={<CardLink href={`/admin/verification/${item.id}/decision`}>Decision</CardLink>}>
              <ul className="flex flex-col gap-1">
                {item.checklist.map((row, i) => (
                  <li key={row.document}>
                    <button
                      type="button"
                      aria-pressed={i === index}
                      onClick={() => setIndex(i)}
                      className={`-mx-2 flex w-[calc(100%+1rem)] items-center justify-between gap-3 rounded-xl px-2 py-2.5 text-left transition ${
                        i === index ? "bg-brand-soft" : "hover:bg-canvas"
                      }`}
                    >
                      <span className="min-w-0">
                        <span className="block text-[13.5px] font-medium text-ink">{row.document}</span>
                        <span className="block text-[12.5px] text-muted">{row.note}</span>
                      </span>
                      <Pill tone={row.ok ? "green" : "amber"}>{row.ok ? "OK" : "Check"}</Pill>
                    </button>
                  </li>
                ))}
              </ul>
            </Card>
          }
        >
          <Card title={doc.document}>
            <div className="flex h-[280px] items-center justify-center overflow-hidden rounded-2xl bg-[#eef2f8] sm:h-[360px]">
              <div
                className="relative flex h-[170px] w-[260px] flex-col justify-between rounded-xl bg-white p-4 shadow-[0_8px_24px_rgba(11,31,58,0.12)] transition-transform duration-200"
                style={{ transform: zoomed ? "scale(1.5)" : "none" }}
              >
                <div className="flex items-start justify-between">
                  <span className="text-[11px] font-semibold tracking-[0.5px] text-muted uppercase">{doc.document}</span>
                  <span className="size-9 rounded-md bg-[#dfe6f1]" />
                </div>
                <div className="flex flex-col gap-1.5">
                  <span className="h-2 w-3/4 rounded bg-[#dfe6f1]" />
                  <span className="h-2 w-1/2 rounded bg-[#dfe6f1]" />
                  <span className="h-2 w-2/3 rounded bg-[#dfe6f1]" />
                </div>
                {/* watermark so a leaked screenshot can be traced back */}
                <span className="pointer-events-none absolute inset-0 flex items-center justify-center text-[11px] font-semibold text-brand/25 select-none">
                  <span className="-rotate-[20deg]">
                    {staffUser.name} · {item.id}
                  </span>
                </span>
              </div>
            </div>
          </Card>
        </Split>
      </div>
    </>
  );
}
