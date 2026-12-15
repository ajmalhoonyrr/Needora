"use client";

import { useParams } from "next/navigation";
import { PageHeader, ButtonLink, Card, Pill, KeyValues, Split, InfoNote } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { api, useAdminData, rupees, label } from "@/lib/admin-api";
import { jobTone, timelineSteps, dateTime, eventActivity, type JobDetail } from "@/data/admin-jobs";
import RecordsRow from "../_components/RecordsRow";
import AdminLoading from "../../loading";

// A-35 Job detail & complete event timeline
export default function JobDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { data: job, error, loading, setData } = useAdminData<JobDetail>(`/admin/jobs/${id}`, ["job.", "payment."]);

  if (loading) return <AdminLoading />;
  if (!job) return <InfoNote tone="red">{error?.message}</InfoNote>;

  // the action endpoint sends back the updated job
  async function runAction(action: "cancel" | "note", reason: string) {
    setData(await api<JobDetail>(`/admin/jobs/${id}/action`, { body: { action, reason } }));
  }

  const accepted = job.quotes.filter((q) => q.status === "ACCEPTED").pop();
  const amount = job.payment?.amount ?? accepted?.total ?? null;
  const pro = job.professional?.name ?? "Not assigned";

  return (
    <>
      <PageHeader
        title={job.code}
        text={`${job.category.name} · ${job.customer.name ?? "Customer"} with ${pro}`}
        back={{ href: "/admin/jobs", label: "Jobs" }}
        actions={
          <>
            <ButtonLink href={`/admin/jobs/${job.id}/dispatch`}>Intervene</ButtonLink>
            <ConfirmAction
              label="Add note"
              title={`Add a note to ${job.code}`}
              text="The note is saved on the job timeline and in the audit log."
              done="Note added to the job"
              onConfirm={(reason) => runAction("note", reason)}
            />
            <ConfirmAction
              label="Cancel with reason"
              variant="danger"
              title={`Cancel ${job.code}`}
              done="Job cancelled and both parties notified"
              onConfirm={(reason) => runAction("cancel", reason)}
            />
          </>
        }
      />

      <Split
        side={
          <>
            <Card title="Job">
              <KeyValues
                items={[
                  { label: "Customer", value: job.customer.name ?? "-" },
                  { label: "Professional", value: pro },
                  { label: "Quote", value: rupees(amount) },
                  { label: "Status", value: <Pill tone={jobTone(job.status)}>{label(job.status)}</Pill> },
                ]}
              />
            </Card>
            <Card title="Linked">
              <KeyValues items={[{ label: "Chat", value: `${job.message_count} messages` }]} />
            </Card>
          </>
        }
      >
        <Card title="Job timeline">
          <ol className="relative ml-1.5 border-l-2 border-[#e3eaf6]">
            {timelineSteps.map((step) => {
              const event = job.events.find((e) => e.event_type === step.event);
              const time = event ? dateTime(event.created_at) : undefined;
              return (
                <li key={step.label} className="relative pb-5 pl-5 last:pb-0">
                  <span
                    className={`absolute top-1 -left-[7px] size-3 rounded-full ring-4 ring-white ${time ? "bg-brand" : "bg-[#cfd8e6]"}`}
                    aria-hidden="true"
                  />
                  <div className="flex flex-wrap items-baseline justify-between gap-x-3">
                    <p className={`text-[13.5px] font-semibold ${time ? "text-ink" : "text-muted"}`}>{step.label}</p>
                    <p className="text-[12px] text-muted">{time ?? "Pending"}</p>
                  </div>
                </li>
              );
            })}
          </ol>
        </Card>
      </Split>

      <RecordsRow
        activity={eventActivity(job.events)}
        related={[
          { title: "Customer", text: "Open the customer profile", meta: "View", href: `/admin/customers/${job.customer.id}` },
          {
            title: "Professional",
            text: "Open the professional profile",
            meta: "View",
            href: job.professional ? `/admin/professionals/${job.professional.id}` : "/admin/professionals",
          },
          { title: "AI analysis", text: "Open the request analysis", meta: "View", href: "/admin/ai" },
          { title: "Payment", text: "Open the transaction", meta: "Open", href: job.payment ? `/admin/payments/${job.payment.id}` : "/admin/payments" },
        ]}
      />
    </>
  );
}
