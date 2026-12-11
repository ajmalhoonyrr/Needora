import { notFound } from "next/navigation";
import { PageHeader, ButtonLink, Card, Pill, KeyValues, Split } from "@/components/admin/ui";
import { ToastButton } from "@/components/admin/interactive";
import { jobs, getJob, jobStatusTone, timelineSteps, jobActivity } from "@/data/admin-jobs";
import RecordsRow from "../_components/RecordsRow";

// demo ids are known ahead of time
export const instant = false;

export function generateStaticParams() {
  return jobs.map((j) => ({ id: j.id }));
}

// A-35 Job detail & complete event timeline
export default async function JobDetailPage(props: PageProps<"/admin/jobs/[id]">) {
  const { id } = await props.params;
  const job = getJob(id);
  if (!job) notFound();

  return (
    <>
      <PageHeader
        title={job.id}
        text={`${job.category} · ${job.customer} with ${job.pro}`}
        back={{ href: "/admin/jobs", label: "Jobs" }}
        actions={
          <>
            <ButtonLink href={`/admin/jobs/${job.id}/dispatch`}>Intervene</ButtonLink>
            <ToastButton label="Message" variant="primary" message="Message sent to the customer and professional" />
          </>
        }
      />

      <Split
        side={
          <>
            <Card title="Job">
              <KeyValues
                items={[
                  { label: "Customer", value: job.customer },
                  { label: "Professional", value: job.pro },
                  { label: "Quote", value: job.amount },
                  { label: "Status", value: <Pill tone={jobStatusTone[job.status]}>{job.status}</Pill> },
                ]}
              />
            </Card>
            <Card title="Linked">
              <KeyValues items={[{ label: "Chat", value: `${job.messages} messages` }]} />
            </Card>
          </>
        }
      >
        <Card title="Job timeline">
          <ol className="relative ml-1.5 border-l-2 border-[#e3eaf6]">
            {timelineSteps.map((step, i) => {
              const time = job.times[i];
              return (
                <li key={step} className="relative pb-5 pl-5 last:pb-0">
                  <span
                    className={`absolute top-1 -left-[7px] size-3 rounded-full ring-4 ring-white ${time ? "bg-brand" : "bg-[#cfd8e6]"}`}
                    aria-hidden="true"
                  />
                  <div className="flex flex-wrap items-baseline justify-between gap-x-3">
                    <p className={`text-[13.5px] font-semibold ${time ? "text-ink" : "text-muted"}`}>{step}</p>
                    <p className="text-[12px] text-muted">{time ?? "Pending"}</p>
                  </div>
                </li>
              );
            })}
          </ol>
        </Card>
      </Split>

      <RecordsRow
        activity={jobActivity}
        related={[
          { title: "Customer", text: "Open the customer profile", meta: "View", href: `/admin/customers/${job.customerId}` },
          { title: "Professional", text: "Open the professional profile", meta: "View", href: "/admin/professionals" },
          { title: "AI analysis", text: "Open the request analysis", meta: "View", href: "/admin/ai" },
          { title: "Payment", text: "Open the transaction", meta: "Open", href: "/admin/payments" },
        ]}
      />
    </>
  );
}
