import { notFound } from "next/navigation";
import { PageHeader, ButtonLink, StatCard, Card, DataTable, Pill, ActivityList, Split } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { professionals, getPro, proStatusTone, proActivity, proRelated } from "@/data/admin-pros";
import SuspendPro from "../_components/SuspendPro";

// demo ids are known ahead of time
export const instant = false;

export function generateStaticParams() {
  return professionals.map((p) => ({ id: p.id }));
}

// A-21 Professional detail & category performance
export default async function ProfessionalDetailPage(props: PageProps<"/admin/professionals/[id]">) {
  const { id } = await props.params;
  const pro = getPro(id);
  if (!pro) notFound();

  const restricted = pro.status === "Restricted";

  return (
    <>
      <PageHeader
        title={pro.name}
        text={`${pro.category} · ${pro.id}`}
        back={{ href: "/admin/professionals", label: "Professionals" }}
        actions={
          <>
            <ConfirmAction
              label={restricted ? "Lift restriction" : "Restrict"}
              title={restricted ? `Lift restriction on ${pro.name}` : `Restrict ${pro.name}`}
              done={restricted ? "Restriction lifted" : "Professional restricted"}
            />
            <SuspendPro name={pro.name} />
            <ButtonLink href={pro.caseId ? `/admin/verification/${pro.caseId}` : "/admin/verification"} variant="primary">
              Open verification
            </ButtonLink>
          </>
        }
      />

      <div className="mb-4 grid grid-cols-2 gap-3 sm:gap-3.5 xl:grid-cols-4">
        <StatCard label="Trust score" value={pro.trust} note={pro.trustNote} icon="star" tone={pro.status === "Active" ? "green" : "amber"} />
        <StatCard label="Completed jobs" value={String(pro.jobs)} icon="wrench" />
        <StatCard label="Earnings" value={pro.earnings} icon="wallet" tone="green" />
        <StatCard label="Disputes" value={String(pro.disputes)} icon="alert" tone={pro.disputes ? "amber" : "green"} />
      </div>

      <div className="mb-4">
        <Split
          side={
            <Card title="Verification">
              <ul className="divide-y divide-[#eef2f8]">
                {pro.documents.map((d) => (
                  <li key={d.name} className="flex items-center justify-between gap-4 py-3 text-[13.5px]">
                    <span className="text-muted">{d.name}</span>
                    <Pill tone={d.status === "Verified" ? "green" : "amber"}>{d.status}</Pill>
                  </li>
                ))}
              </ul>
            </Card>
          }
        >
          <Card title="Category performance">
            <DataTable
              rows={pro.performance}
              rowKey={(r) => r.category}
              columns={[
                { label: "Category", cell: (r) => <span className="font-semibold text-ink">{r.category}</span> },
                { label: "Jobs", cell: (r) => r.jobs },
                { label: "Rating", cell: (r) => r.rating },
                { label: "Cancel rate", cell: (r) => r.cancelRate },
                { label: "Status", cell: (r) => <Pill tone={proStatusTone[r.status]}>{r.status}</Pill> },
              ]}
            />
          </Card>
        </Split>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={proActivity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={proRelated} />
        </Card>
      </div>
    </>
  );
}
