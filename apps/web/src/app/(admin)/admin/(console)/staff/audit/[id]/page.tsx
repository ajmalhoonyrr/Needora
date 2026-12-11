import { notFound } from "next/navigation";
import { PageHeader, Card, KeyValues, Split } from "@/components/admin/ui";
import { ToastButton } from "@/components/admin/interactive";
import { auditEvents, getAuditEvent } from "@/data/admin-staff";
import BottomCards from "../../_components/BottomCards";

// demo ids are known ahead of time
export const instant = false;

export function generateStaticParams() {
  return auditEvents.map((e) => ({ id: e.id }));
}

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

// A-53 Audit Log Event Detail & Diff
export default async function AuditEventPage(props: PageProps<"/admin/staff/audit/[id]">) {
  const { id } = await props.params;
  const event = getAuditEvent(id);
  if (!event) notFound();

  return (
    <>
      <PageHeader
        title={`Audit Event ${event.id}`}
        text="Who changed what"
        back={{ href: "/admin/staff", label: "Audit log" }}
        actions={<ToastButton label="Export" icon="download" message={`${event.id} exported`} />}
      />

      <Split
        side={
          <Card title="Event">
            <KeyValues
              items={[
                { label: "Actor", value: event.actor },
                { label: "Time", value: event.time },
                { label: "Area", value: event.area },
                // IP is hidden from staff screens for privacy
                { label: "IP", value: "hidden" },
              ]}
            />
          </Card>
        }
      >
        <Card title="Change">
          <ul className="flex flex-col gap-1.5 text-[13px]">
            {event.changes.map((c) => [
              c.before !== undefined && <DiffLine key={`${c.field}-old`} kind="removed" text={`${c.field}: ${c.before}`} />,
              c.after !== undefined && <DiffLine key={`${c.field}-new`} kind="added" text={`${c.field}: ${c.after}`} />,
            ])}
            {event.context.map((c) => (
              <DiffLine key={c.field} kind="same" text={`${c.field}: ${c.value}`} />
            ))}
          </ul>
        </Card>
      </Split>

      <BottomCards />
    </>
  );
}
