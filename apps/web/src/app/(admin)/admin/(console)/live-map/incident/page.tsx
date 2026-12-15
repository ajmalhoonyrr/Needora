"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { PageHeader, Card, Pill, KeyValues, ActivityList, Split, InfoNote, EmptyState, ButtonLink } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { api, useAdminData, label } from "@/lib/admin-api";
import { eventActivity, type JobDetail, type LiveData } from "@/data/admin-jobs";
import AdminLoading from "../../loading";

// A-37 Operations incident & live intervention.
// An incident is a live-map alert (disputed or emergency job). Actions are saved as notes on that job.
export default function IncidentPage() {
  const params = useSearchParams();
  const live = useAdminData<LiveData>("/admin/live", ["job.", "dispute."]);
  const jobId = params.get("job") ?? live.data?.jobs.find((j) => j.kind === "alert")?.id ?? null;
  const detail = useAdminData<JobDetail>(jobId ? `/admin/jobs/${jobId}` : null, ["job."]);

  if (live.loading) return <AdminLoading />;
  if (!live.data) return <InfoNote tone="red">{live.error?.message}</InfoNote>;
  if (!jobId) {
    return (
      <>
        <PageHeader title="Incident" text="Nothing needs attention" back={{ href: "/admin/live-map", label: "Live map" }} />
        <Card>
          <EmptyState title="No open incidents" text="Disputed and emergency jobs show up here." action={<ButtonLink href="/admin/live-map">Back to the map</ButtonLink>} />
        </Card>
      </>
    );
  }
  if (detail.loading) return <AdminLoading />;
  if (!detail.data) return <InfoNote tone="red">{detail.error?.message}</InfoNote>;

  const job = detail.data;
  const emergency = job.urgency === "EMERGENCY";

  async function addNote(prefix: string, reason: string) {
    detail.setData(await api<JobDetail>(`/admin/jobs/${job.id}/action`, { body: { action: "note", reason: `${prefix}: ${reason}` } }));
  }

  return (
    <>
      <PageHeader
        title={`Incident ${job.code}`}
        text={job.status === "DISPUTED" ? "Job is disputed" : emergency ? "Emergency request" : job.title}
        back={{ href: "/admin/live-map", label: "Live map" }}
        actions={
          <>
            <ConfirmAction
              label="Escalate"
              variant="danger"
              title={`Escalate ${job.code}`}
              done="Incident escalated and noted on the job"
              onConfirm={(reason) => addNote("Escalated", reason)}
            />
            <ConfirmAction
              label="Close incident"
              variant="primary"
              title={`Close incident on ${job.code}`}
              done="Incident closed"
              confirmLabel="Close incident"
              onConfirm={(reason) => addNote("Incident closed", reason)}
            />
          </>
        }
      />

      <Split
        side={
          <Card title="Incident">
            <KeyValues
              items={[
                {
                  label: "Job",
                  value: (
                    <Link href={`/admin/jobs/${job.id}`} className="hover:text-brand-ink hover:underline">
                      {job.code}
                    </Link>
                  ),
                },
                { label: "Severity", value: <Pill tone={emergency ? "red" : "amber"}>{emergency ? "High" : "Medium"}</Pill> },
                { label: "Status", value: label(job.status) },
              ]}
            />
          </Card>
        }
      >
        <Card title="Actions">
          <ActivityList items={eventActivity(job.events, 5)} />
        </Card>
      </Split>
    </>
  );
}
