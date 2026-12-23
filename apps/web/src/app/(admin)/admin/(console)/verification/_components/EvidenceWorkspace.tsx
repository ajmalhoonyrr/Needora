"use client";

import { useState } from "react";
import { PageHeader, Card, CardLink, KeyValues, Pill, buttonClass, Split, EmptyState } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { docName, skillNames, type AdminProDetail } from "@/data/admin-pros";
import { api, getStaffUser, shortDate } from "@/lib/admin-api";

// A-22 body. Lives in one client component so the header "Zoom" button can control the viewer.
// Document images come from short lived signed URLs.
export default function EvidenceWorkspace({ pro, onChange }: { pro: AdminProDetail; onChange: () => void }) {
  const [index, setIndex] = useState(0);
  const [zoomed, setZoomed] = useState(false);
  const doc = pro.documents[Math.min(index, pro.documents.length - 1)];

  // name for the watermark, read from the saved login
  const staff = getStaffUser();
  const staffName = staff?.full_name ?? staff?.phone ?? "";

  async function markVerified(reason: string) {
    await api(`/admin/documents/${doc.id}/review`, { body: { status: "APPROVED", note: reason } });
    onChange();
  }

  return (
    <>
      <PageHeader
        title="Evidence Viewer"
        text={`${pro.name} · ${skillNames(pro)} application`}
        back={{ href: "/admin/verification", label: "Verification Queue" }}
        actions={
          doc && (
            <>
              <button type="button" aria-pressed={zoomed} onClick={() => setZoomed(!zoomed)} className={buttonClass("ghost")}>
                {zoomed ? "Zoom out" : "Zoom"}
              </button>
              {doc.review_status !== "APPROVED" && (
                <ConfirmAction
                  label="Mark verified"
                  variant="primary"
                  title={`Mark ${docName(doc.document_type)} verified`}
                  done={`${docName(doc.document_type)} marked verified`}
                  onConfirm={markVerified}
                />
              )}
            </>
          )
        }
      />

      <div className="mb-4">
        <Split
          side={
            <>
            <Card title="From the application" className="mb-4">
              <KeyValues
                items={[
                  { label: "Name", value: pro.name },
                  { label: "CNIC number", value: pro.cnic_number ?? "Not given" },
                  { label: "Date of birth", value: pro.date_of_birth ? shortDate(pro.date_of_birth) : "Not given" },
                  { label: "Visit fee asked", value: pro.asked_visit_fee ? `Rs ${pro.asked_visit_fee}` : "Not given" },
                  { label: "Hourly rate asked", value: pro.hourly_rate ? `Rs ${pro.hourly_rate}` : "Not given" },
                ]}
              />
            </Card>
            <Card title="Checklist" action={<CardLink href={`/admin/verification/${pro.id}/decision`}>Decision</CardLink>}>
              {pro.documents.length === 0 && <p className="py-2 text-[13.5px] text-muted">No documents uploaded yet.</p>}
              <ul className="flex flex-col gap-1">
                {pro.documents.map((row, i) => (
                  <li key={row.id}>
                    <button
                      type="button"
                      aria-pressed={i === index}
                      onClick={() => setIndex(i)}
                      className={`-mx-2 flex w-[calc(100%+1rem)] items-center justify-between gap-3 rounded-xl px-2 py-2.5 text-left transition ${
                        i === index ? "bg-brand-soft" : "hover:bg-canvas"
                      }`}
                    >
                      <span className="min-w-0">
                        <span className="block text-[13.5px] font-medium text-ink">{docName(row.document_type)}</span>
                        <span className="block text-[12.5px] text-muted">{row.review_note ?? `Uploaded ${shortDate(row.created_at)}`}</span>
                      </span>
                      <Pill tone={row.review_status === "APPROVED" ? "green" : row.review_status === "REJECTED" ? "red" : "amber"}>
                        {row.review_status === "APPROVED" ? "OK" : row.review_status === "REJECTED" ? "Rejected" : "Check"}
                      </Pill>
                    </button>
                  </li>
                ))}
              </ul>
            </Card>
            </>
          }
        >
          {doc ? (
            <Card title={docName(doc.document_type)}>
              <div className="relative flex h-[280px] items-center justify-center overflow-hidden rounded-2xl bg-[#eef2f8] sm:h-[360px]">
                {doc.url ? (
                  // signed url from our storage, so a plain img is enough here
                  // eslint-disable-next-line @next/next/no-img-element
                  <img
                    src={doc.url}
                    alt={docName(doc.document_type)}
                    className="max-h-full max-w-full object-contain transition-transform duration-200"
                    style={{ transform: zoomed ? "scale(1.5)" : "none" }}
                  />
                ) : (
                  <p className="text-[13px] text-muted">This file could not be loaded.</p>
                )}
                {/* watermark so a leaked screenshot can be traced back */}
                <span className="pointer-events-none absolute inset-0 flex items-center justify-center text-[13px] font-semibold text-brand/25 select-none">
                  <span className="-rotate-[20deg]">
                    {staffName} · {pro.id.slice(0, 8)}
                  </span>
                </span>
              </div>
            </Card>
          ) : (
            <Card>
              <EmptyState title="No documents" text="This professional has not uploaded any documents yet." />
            </Card>
          )}
        </Split>
      </div>
    </>
  );
}
