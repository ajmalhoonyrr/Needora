"use client";

import { useParams } from "next/navigation";
import { PageHeader, Card, Pill, KeyValues, ActivityList, Split, InfoNote } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { proRelated, auditActivity, skillNames, proStatus, proStatusTone, type AdminProDetail } from "@/data/admin-pros";
import { api, useAdminData, shortDate, label } from "@/lib/admin-api";

// A-23 Verification decision
export default function DecisionPage() {
  const { id } = useParams<{ id: string }>();
  const { data: pro, error, reload } = useAdminData<AdminProDetail>(`/admin/professionals/${id}`, ["verification."]);

  if (!pro) {
    return (
      <>
        <PageHeader title="Verification Decision" back={{ href: `/admin/verification/${id}`, label: "Evidence Viewer" }} />
        <InfoNote tone={error ? "red" : "blue"}>{error ? error.message : "Loading application..."}</InfoNote>
      </>
    );
  }

  function decide(decision: "APPROVE" | "REJECT" | "NEEDS_INFO") {
    return async (reason: string) => {
      await api(`/admin/professionals/${id}/decision`, { body: { decision, reason } });
      reload();
    };
  }

  const started = pro.review_history.find((a) => a.action === "verification_started");
  const decided = [...pro.review_history].reverse().find((a) => a.action.startsWith("verification_") && a.action !== "verification_started");
  const flow = [
    { step: "Submitted", when: pro.submitted_at ? shortDate(pro.submitted_at) : "Waiting", done: !!pro.submitted_at },
    { step: "Review started", when: started ? shortDate(started.created_at) : "Waiting", done: !!started },
    { step: decided ? label(decided.action.replace("verification_", "")) : "Decision", when: decided ? shortDate(decided.created_at) : "Waiting", done: !!decided },
    { step: "Account live", when: pro.approved_at ? shortDate(pro.approved_at) : "Next", done: pro.verification_status === "APPROVED" },
  ];
  const status = proStatus(pro);

  return (
    <>
      <PageHeader
        title="Verification Decision"
        text={`${pro.name} · ${label(pro.verification_status)}`}
        back={{ href: `/admin/verification/${pro.id}`, label: "Evidence Viewer" }}
        actions={
          <>
            <ConfirmAction label="Request more info" title={`Ask ${pro.name} for more info`} done="Info request sent" onConfirm={decide("NEEDS_INFO")} />
            <ConfirmAction label="Reject" variant="danger" title={`Reject ${pro.name}`} done="Application rejected" onConfirm={decide("REJECT")} />
            <ConfirmAction
              label="Approve"
              variant="primary"
              title={`Approve ${pro.name}`}
              text="The account goes live once you confirm. A reason is required."
              done="Application approved"
              onConfirm={decide("APPROVE")}
            />
          </>
        }
      />

      <div className="mb-4">
        <Split
          side={
            <Card title="Review steps">
              <ol className="flex flex-col">
                {flow.map((s) => (
                  <li key={s.step} className="flex items-center gap-3 border-b border-[#eef2f8] py-3 last:border-0">
                    <span className={`size-2.5 shrink-0 rounded-full ${s.done ? "bg-[#019762]" : "bg-[#cfd8e6]"}`} />
                    <span className="flex-1 text-[13.5px] font-medium text-ink">{s.step}</span>
                    <span className="text-[12.5px] text-muted">{s.when}</span>
                  </li>
                ))}
              </ol>
            </Card>
          }
        >
          <Card title="Application">
            <KeyValues
              items={[
                { label: "Applicant", value: pro.name },
                { label: "Category", value: skillNames(pro) },
                {
                  label: "Documents",
                  value: `${pro.documents.filter((d) => d.review_status === "APPROVED").length} of ${pro.documents.length} verified`,
                },
                { label: "Status", value: <Pill tone={proStatusTone[status]}>{label(pro.verification_status)}</Pill> },
                ...(pro.review_reason ? [{ label: "Last reason", value: pro.review_reason }] : []),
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
