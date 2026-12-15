"use client";

import { useParams } from "next/navigation";
import { PageHeader, ButtonLink, Card, KeyValues, Split, EmptyState } from "@/components/admin/ui";
import { api, useAdminData, shortDate, timeAgo, label } from "@/lib/admin-api";
import { isOpenDispute, type ApiDisputeDetail } from "@/data/admin-money";
import ReasonButton from "../../payments/_components/ReasonButton";

// A-38 Dispute evidence investigation
export default function DisputeEvidencePage() {
  const { id } = useParams<{ id: string }>();
  const { data: dispute, error, loading, reload } = useAdminData<ApiDisputeDetail>(`/admin/disputes/${id}`, ["dispute.", "payment.", "job."]);

  if (loading) return <p className="py-10 text-center text-[13.5px] text-muted">Loading dispute...</p>;
  if (error || !dispute) return <EmptyState title="Could not load this dispute" text={error?.message ?? "Dispute not found."} />;

  const open = isOpenDispute(dispute.status);
  const byPro = dispute.opened_by_role === "pro";
  // latest note written by the other side (not staff)
  const otherRole = byPro ? "customer" : "professional";
  const reply = [...dispute.notes].reverse().find((n) => n.author_roles.includes(otherRole) && !n.author_roles.some(isStaffRole));
  const claim = dispute.details ? `${dispute.reason}. ${dispute.details}` : dispute.reason;
  const replyText = reply?.body ?? "No reply yet";

  async function requestEvidence(note: string) {
    await api(`/admin/disputes/${id}/status`, { body: { status: "EVIDENCE_REQUESTED", note, assign_to_me: true } });
    reload();
    return "Evidence request sent to both parties";
  }

  async function messageParties(body: string) {
    await api(`/admin/disputes/${id}/notes?internal=false`, { body: { body } });
    reload();
    return "Message sent to both parties";
  }

  async function addNote(body: string) {
    await api(`/admin/disputes/${id}/notes?internal=true`, { body: { body } });
    reload();
    return "Internal note saved";
  }

  return (
    <>
      <PageHeader
        title={`${dispute.code} Evidence`}
        text="Both sides of the dispute"
        back={{ href: "/admin/disputes", label: "Disputes" }}
        actions={
          <>
            {open && (
              <ReasonButton
                label="Request more"
                title="Request more evidence"
                text="Both parties get a notification with this message."
                field="Message"
                confirmLabel="Send request"
                onConfirm={requestEvidence}
              />
            )}
            <ReasonButton
              label="Message parties"
              title="Message both parties"
              text="The customer and the professional can see this message."
              field="Message"
              confirmLabel="Send"
              onConfirm={messageParties}
            />
            <ReasonButton label="Add note" title="Internal note" text="Only staff can see this note." field="Note" confirmLabel="Save note" onConfirm={addNote} />
            <ButtonLink href={`/admin/disputes/${dispute.id}/decision`} variant="primary">
              {open ? "Go to decision" : "View decision"}
            </ButtonLink>
          </>
        }
      />

      <Split
        side={
          <Card title="Case">
            <KeyValues
              items={[
                { label: "Opened", value: timeAgo(dispute.created_at) },
                { label: "Status", value: label(dispute.status) },
                { label: "Evidence received", value: dispute.evidence.length ? `${dispute.evidence.length} file(s)` : "None" },
                { label: "Decision", value: open ? "Pending" : `${label(dispute.status)} on ${shortDate(dispute.resolved_at)}` },
              ]}
            />
          </Card>
        }
      >
        <div className="flex flex-col gap-4">
          <Card title="Statements">
            <div className="grid gap-3 sm:grid-cols-2">
              <div className="rounded-xl bg-canvas p-4">
                <p className="text-[12px] font-medium text-muted">{byPro ? "Professional claim" : "Customer claim"}</p>
                <p className="mt-1 text-[14px] font-semibold text-ink">{claim}</p>
              </div>
              <div className="rounded-xl bg-canvas p-4">
                <p className="text-[12px] font-medium text-muted">{byPro ? "Customer reply" : "Professional reply"}</p>
                <p className="mt-1 text-[14px] font-semibold text-ink">{replyText}</p>
              </div>
            </div>
            {dispute.evidence.length > 0 && (
              <div className="mt-3 flex flex-wrap gap-2">
                {dispute.evidence.map((e, i) => (
                  <a key={e.path} href={e.url} target="_blank" rel="noreferrer" className="text-[13px] font-semibold text-brand-ink hover:underline">
                    Evidence {i + 1}
                  </a>
                ))}
              </div>
            )}
          </Card>

          <Card title="Notes">
            {dispute.notes.length ? (
              <ul className="flex flex-col gap-3">
                {dispute.notes.map((n) => (
                  <li key={n.id} className="text-[13.5px]">
                    <p className="font-medium text-ink">
                      {n.author ?? "Someone"}
                      {n.is_internal && <span className="text-muted"> (internal)</span>}
                      <span className="ml-2 text-[12px] font-normal text-muted">{timeAgo(n.created_at)}</span>
                    </p>
                    <p className="text-[12.5px] text-muted">{n.body}</p>
                  </li>
                ))}
              </ul>
            ) : (
              <p className="text-[13.5px] text-muted">No notes yet.</p>
            )}
          </Card>
        </div>
      </Split>
    </>
  );
}

function isStaffRole(role: string) {
  return ["support", "admin", "super_admin"].includes(role);
}
