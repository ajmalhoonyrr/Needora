"use client";

import { useParams } from "next/navigation";
import { PageHeader, ButtonLink, StatCard, Card, DataTable, KeyValues, Pill, ActivityList, Split, InfoNote } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import {
  proStatus,
  proStatusTone,
  proRelated,
  skillStatus,
  skillNames,
  trustNote,
  docName,
  docStatus,
  auditActivity,
  type AdminProDetail,
} from "@/data/admin-pros";
import { api, useAdminData, rupees } from "@/lib/admin-api";
import SuspendPro from "../_components/SuspendPro";

// A-21 Professional detail & category performance
export default function ProfessionalDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { data: pro, error, reload } = useAdminData<AdminProDetail>(`/admin/professionals/${id}`, [
    "verification.",
    "account.",
    "job.",
    "pro.updated",
  ]);

  if (!pro) {
    return (
      <>
        <PageHeader title="Professional" back={{ href: "/admin/professionals", label: "Professionals" }} />
        <InfoNote tone={error ? "red" : "blue"}>{error ? error.message : "Loading professional..."}</InfoNote>
      </>
    );
  }

  const status = proStatus(pro);
  const restricted = status === "Restricted" && pro.verification_status !== "REJECTED";

  // restrict locks the account; lifting it also brings a suspended profile back
  async function toggleRestriction(reason: string) {
    if (!restricted) {
      await api(`/admin/users/${pro!.user_id}/status`, { method: "PATCH", body: { status: "SUSPENDED", reason } });
    } else {
      if (pro!.account_status !== "ACTIVE") {
        await api(`/admin/users/${pro!.user_id}/status`, { method: "PATCH", body: { status: "ACTIVE", reason } });
      }
      if (pro!.verification_status === "SUSPENDED") {
        await api(`/admin/professionals/${id}/decision`, { body: { decision: "REINSTATE", reason } });
      }
    }
    reload();
  }

  // per category numbers come from the recent jobs list
  const performance = pro.skills.map((s) => {
    const jobs = pro.jobs.filter((j) => j.category.id === s.category_id);
    const done = jobs.filter((j) => ["COMPLETED", "CLOSED"].includes(j.status)).length;
    const cancelled = jobs.filter((j) => j.status === "CANCELLED").length;
    return {
      category: s.category ?? "-",
      jobs: done,
      cancelRate: jobs.length ? `${Math.round((cancelled / jobs.length) * 100)}%` : "-",
      status: skillStatus(s.status),
    };
  });

  return (
    <>
      <PageHeader
        title={pro.name}
        text={`${skillNames(pro)} · ${pro.phone}`}
        back={{ href: "/admin/professionals", label: "Professionals" }}
        actions={
          <>
            <ConfirmAction
              label={restricted ? "Lift restriction" : "Restrict"}
              title={restricted ? `Lift restriction on ${pro.name}` : `Restrict ${pro.name}`}
              done={restricted ? "Restriction lifted" : "Professional restricted"}
              onConfirm={toggleRestriction}
            />
            {pro.verification_status !== "SUSPENDED" && <SuspendPro id={pro.id} name={pro.name} onDone={reload} />}
            <ButtonLink href={`/admin/verification/${pro.id}`} variant="primary">
              Open verification
            </ButtonLink>
          </>
        }
      />

      <div className="mb-4 grid grid-cols-2 gap-3 sm:gap-3.5 xl:grid-cols-4">
        <StatCard label="Trust score" value={String(pro.trust_score)} note={trustNote(pro)} icon="star" tone={status === "Active" ? "green" : "amber"} />
        <StatCard label="Completed jobs" value={String(pro.jobs_completed)} icon="wrench" />
        <StatCard label="Earnings" value={rupees(pro.earnings_total)} icon="wallet" tone="green" />
        <StatCard label="Disputes" value={String(pro.disputes)} icon="alert" tone={pro.disputes ? "amber" : "green"} />
      </div>

      <div className="mb-4">
        <Split
          side={
            <Card title="Verification">
              {pro.documents.length === 0 && <p className="py-3 text-[13.5px] text-muted">No documents uploaded yet.</p>}
              <ul className="divide-y divide-[#eef2f8]">
                {pro.documents.map((d) => {
                  const s = docStatus[d.review_status] ?? docStatus.PENDING;
                  return (
                    <li key={d.id} className="flex items-center justify-between gap-4 py-3 text-[13.5px]">
                      <span className="text-muted">{docName(d.document_type)}</span>
                      <Pill tone={s.tone}>{s.text}</Pill>
                    </li>
                  );
                })}
              </ul>
            </Card>
          }
        >
          <Card title="Category performance">
            <DataTable
              rows={performance}
              rowKey={(r) => r.category}
              empty="No categories on this profile yet."
              columns={[
                { label: "Category", cell: (r) => <span className="font-semibold text-ink">{r.category}</span> },
                { label: "Jobs", cell: (r) => r.jobs },
                { label: "Rating", cell: () => (pro.rating_count ? pro.rating.toFixed(1) : "-") },
                { label: "Cancel rate", cell: (r) => r.cancelRate },
                { label: "Status", cell: (r) => <Pill tone={proStatusTone[r.status]}>{r.status}</Pill> },
              ]}
            />
          </Card>
          <Card title="Skills & equipment" className="mt-4">
            <KeyValues
              items={[
                { label: "Skills", value: pro.sub_skills.join(", ") || "Not added" },
                { label: "Equipment", value: pro.equipment.join(", ") || "Not added" },
              ]}
            />
          </Card>
        </Split>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={auditActivity([...pro.review_history].reverse().slice(0, 4))} />
        </Card>
        <Card title="Related records">
          <ActivityList items={proRelated} />
        </Card>
      </div>
    </>
  );
}
