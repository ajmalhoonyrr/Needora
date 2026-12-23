"use client";

import { useState } from "react";
import { useParams } from "next/navigation";
import { PageHeader, Card, EmptyState, InfoNote, KeyValues, Pill, RowLink, Split, buttonClass } from "@/components/admin/ui";
import { TextArea } from "@/components/ui/FormFields";
import { api, ApiError, label, timeAgo, useAdminData } from "@/lib/admin-api";
import { supportTone, type ApiTicketDetail } from "@/data/admin-support";

// One support ticket: the conversation and the reply box
export default function TicketPage() {
  const { id } = useParams<{ id: string }>();
  const { data: ticket, loading, error, reload } = useAdminData<ApiTicketDetail>(`/admin/tickets/${id}`, ["ticket."]);
  const [text, setText] = useState("");
  const [failed, setFailed] = useState("");
  const [busy, setBusy] = useState(false);

  if (loading) return <p className="py-10 text-center text-[13.5px] text-muted">Loading ticket...</p>;
  if (error || !ticket) return <EmptyState title="Could not load this ticket" text={error?.message ?? "Ticket not found."} />;

  async function send(status: "ANSWERED" | "CLOSED") {
    if (text.trim().length < 2) {
      setFailed("Write a reply first.");
      return;
    }
    setFailed("");
    setBusy(true);
    try {
      await api(`/admin/tickets/${id}/reply`, { body: { body: text.trim(), status } });
      setText("");
      await reload();
    } catch (e) {
      setFailed(e instanceof ApiError ? e.message : "Could not send the reply.");
    } finally {
      setBusy(false);
    }
  }

  const isPro = ticket.user.roles.includes("professional");
  const closed = ticket.status === "CLOSED";

  return (
    <>
      <PageHeader title={ticket.code} text={ticket.subject} back={{ href: "/admin/support", label: "Support" }} />
      <Split
        side={
          <Card title="Ticket">
            <KeyValues
              items={[
                { label: "From", value: isPro ? (ticket.user.full_name ?? "-") : <RowLink href={`/admin/customers/${ticket.user.id}`}>{ticket.user.full_name ?? "Customer"}</RowLink> },
                { label: "Role", value: isPro ? "Professional" : "Customer" },
                { label: "Phone", value: ticket.user.phone },
                { label: "Topic", value: ticket.priority === "HIGH" ? <Pill tone="red">{ticket.topic}</Pill> : ticket.topic },
                { label: "Job", value: ticket.job_id ? <RowLink href={`/admin/jobs/${ticket.job_id}`}>Open job</RowLink> : "-" },
                { label: "Status", value: <Pill tone={supportTone(ticket.status)}>{label(ticket.status)}</Pill> },
              ]}
            />
          </Card>
        }
      >
        <Card title="Conversation">
          <ul className="flex flex-col gap-3">
            {ticket.messages.map((m) => (
              <li key={m.id} className={`max-w-[85%] rounded-2xl px-4 py-3 ${m.from_staff ? "self-end bg-brand-soft" : "self-start bg-canvas"}`}>
                <p className="text-[12px] text-muted">
                  {m.from_staff ? "Needora support" : (ticket.user.full_name ?? "User")} · {timeAgo(m.created_at)}
                </p>
                <p dir="auto" className="mt-1 text-[14px] break-words whitespace-pre-line text-ink">
                  {m.body}
                </p>
                {m.attachments.map((url, i) => (
                  <a key={url} href={url} target="_blank" rel="noreferrer" className="mt-2 block text-[13px] font-semibold text-brand-ink hover:underline">
                    Open photo {i + 1}
                  </a>
                ))}
              </li>
            ))}
          </ul>
        </Card>

        {closed ? (
          <InfoNote>This ticket is closed. The user can open a new one from the app.</InfoNote>
        ) : (
          <Card title="Reply">
            <TextArea label="Message" name="reply" rows={4} maxLength={1500} value={text} error={failed} onChange={(e) => setText(e.target.value)} />
            <div className="mt-4 flex justify-end gap-2.5">
              <button type="button" disabled={busy} onClick={() => send("CLOSED")} className={buttonClass("ghost")}>
                Reply and close
              </button>
              <button type="button" disabled={busy} onClick={() => send("ANSWERED")} className={buttonClass("primary")}>
                {busy ? "Sending..." : "Send reply"}
              </button>
            </div>
          </Card>
        )}
      </Split>
    </>
  );
}
