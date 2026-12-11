import Link from "next/link";
import { PageHeader, Card, Pill, KeyValues, ActivityList, Split } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { incident, incidentActions } from "@/data/admin-jobs";

// A-37 Operations incident & live intervention
export default function IncidentPage() {
  return (
    <>
      <PageHeader
        title={`Incident ${incident.id}`}
        text={incident.title}
        back={{ href: "/admin/live-map", label: "Live map" }}
        actions={
          <>
            <ConfirmAction label="Escalate" variant="danger" title={`Escalate ${incident.id}`} done="Incident escalated to the duty manager" />
            <ConfirmAction label="Close incident" variant="primary" title={`Close ${incident.id}`} done="Incident closed" confirmLabel="Close incident" />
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
                    <Link href={`/admin/jobs/${incident.jobId}`} className="hover:text-brand-ink hover:underline">
                      {incident.jobId}
                    </Link>
                  ),
                },
                { label: "Severity", value: <Pill tone="red">{incident.severity}</Pill> },
                { label: "Owner", value: incident.owner },
              ]}
            />
          </Card>
        }
      >
        <Card title="Actions">
          <ActivityList items={incidentActions} />
        </Card>
      </Split>
    </>
  );
}
