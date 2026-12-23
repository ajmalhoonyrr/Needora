"use client";

import { useParams } from "next/navigation";
import { PageHeader, Card, KeyValues, Split, EmptyState, buttonClass } from "@/components/admin/ui";
import { label, shortDate, useAdminData } from "@/lib/admin-api";
import type { AuditEntry } from "@/data/admin-staff";
import BottomCards from "../../_components/BottomCards";
import LoadNote from "../../_components/LoadNote";

// one line of the diff; the sign is read out for screen readers
function DiffLine({ kind, text }: { kind: "removed" | "added" | "same"; text: string }) {
  const look = {
    removed: { row: "bg-[#fdecec] text-[#8f1c13]", sign: "-", label: "Removed" },
    added: { row: "bg-[#e8f7f0] text-[#02603f]", sign: "+", label: "Added" },
    same: { row: "bg-canvas text-ink", sign: "", label: "Unchanged" },
  }[kind];
  return (
    <li className={`flex gap-3 rounded-lg px-3 py-1.5 ${look.row}`}>
      {look.sign && (
        <span aria-hidden="true" className="w-2 shrink-0 font-bold">
          {look.sign}
        </span>
      )}
      <span className="sr-only">{look.label}: </span>
      <span className="min-w-0 break-all">{text}</span>
    </li>
  );
}

function show(value: unknown) {
  return typeof value === "string" ? value : JSON.stringify(value);
}

// turns the audit meta into diff lines:
// settings keep {old, new}, category edits keep {changes: {...}}, the rest are plain values
function diffLines(event: AuditEntry) {
  const meta = event.meta ?? {};
  const lines: { kind: "removed" | "added" | "same"; text: string }[] = [];
  const field = event.target_type === "setting" ? (event.target_id ?? "value") : "value";
  if ("old" in meta) lines.push({ kind: "removed", text: `${field}: ${show(meta.old)}` });
  if ("new" in meta) lines.push({ kind: "added", text: `${field}: ${show(meta.new)}` });
  if (meta.changes && typeof meta.changes === "object") {
    for (const [key, value] of Object.entries(meta.changes)) lines.push({ kind: "added", text: `${key}: ${show(value)}` });
  }
  for (const [key, value] of Object.entries(meta)) {
    if (key !== "old" && key !== "new" && key !== "changes") lines.push({ kind: "same", text: `${key}: ${show(value)}` });
  }
  if (event.target_id && event.target_type !== "setting") lines.push({ kind: "same", text: `${event.target_type}: ${event.target_id}` });
  if (event.reason) lines.push({ kind: "same", text: `reason: ${event.reason}` });
  return lines;
}

// saves the event as a small JSON file
function download(event: AuditEntry, code: string) {
  const link = document.createElement("a");
  link.href = URL.createObjectURL(new Blob([JSON.stringify(event, null, 2)], { type: "application/json" }));
  link.download = `needora-audit-${code}.json`;
  link.click();
}

// A-53 Audit Log Event Detail & Diff
// There is no GET /admin/audit/{id}, so the event is picked from the latest 500 rows.
export default function AuditEventPage() {
  const { id } = useParams<{ id: string }>();
  const { data, loading, error } = useAdminData<{ items: AuditEntry[] }>("/admin/audit?limit=500");
  const event = data?.items.find((e) => e.id === id);

  if (!event) {
    return (
      <Card>
        {data ? <EmptyState title="Event not found" text="It may be older than the last 500 changes." /> : <LoadNote loading={loading} error={error} />}
      </Card>
    );
  }

  const code = event.id.slice(0, 8).toUpperCase();
  const time = `${shortDate(event.created_at)} ${new Date(event.created_at).toLocaleTimeString("en-PK", { hour: "2-digit", minute: "2-digit" })}`;

  return (
    <>
      <PageHeader
        title={`Audit Event ${code}`}
        text={label(event.action)}
        back={{ href: "/admin/staff", label: "Audit log" }}
        actions={
          <button type="button" onClick={() => download(event, code)} className={buttonClass()}>
            Export
          </button>
        }
      />

      <Split
        side={
          <Card title="Event">
            <KeyValues
              items={[
                { label: "Actor", value: event.admin ?? "-" },
                { label: "Time", value: time },
                { label: "Area", value: label(event.target_type) },
                // IP is hidden from staff screens for privacy
                { label: "IP", value: "hidden" },
              ]}
            />
          </Card>
        }
      >
        <Card title="Change">
          <ul className="flex flex-col gap-1.5 text-[13px]">
            {diffLines(event).map((line, i) => (
              <DiffLine key={i} kind={line.kind} text={line.text} />
            ))}
          </ul>
        </Card>
      </Split>

      <BottomCards />
    </>
  );
}
