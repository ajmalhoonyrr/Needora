"use client";

import { useEffect, useState } from "react";
import { PageHeader, Card, DataTable, Pill, RowLink, StatCard, ActivityList, InfoNote, buttonClass } from "@/components/admin/ui";
import { FilterBar, useListFilter } from "@/components/admin/interactive";
import { caseStatus, caseStatusTone, proRelated, auditActivity, skillNames, type AdminPro, type AuditItem, type QueueItem } from "@/data/admin-pros";
import { api, ApiError, useAdminData, getStaffUser, timeAgo } from "@/lib/admin-api";

// A-05 Verification queue & review
export default function VerificationPage() {
  const [chip, setChip] = useState("All");
  const [message, setMessage] = useState("");
  const { data, error, loading, reload } = useAdminData<{ items: QueueItem[] }>("/admin/verification", ["verification."]);
  const approved = useAdminData<{ items: AdminPro[] }>("/admin/professionals?status=APPROVED&limit=200", ["verification."]);
  const activity = useAdminData<{ items: AuditItem[] }>("/admin/audit?target_type=professional&limit=4", ["verification."]);
  const queue = data?.items ?? [];

  // RequireStaff only renders this page in the browser, so localStorage is safe here
  const me = getStaffUser()?.id ?? null;

  useEffect(() => {
    if (!message) return;
    const timer = setTimeout(() => setMessage(""), 3200);
    return () => clearTimeout(timer);
  }, [message]);

  // chips here overlap (an unclaimed case can also be over SLA), so each one is its own test
  const chipTest: Record<string, (c: QueueItem) => boolean> = {
    All: () => true,
    Unclaimed: (c) => !c.reviewer_id,
    Mine: (c) => !!me && c.reviewer_id === me,
    "Over SLA": (c) => c.over_sla,
  };

  const list = useListFilter(queue, (c) => `${c.name} ${skillNames(c)} ${c.phone}`);
  const rows = list.filtered.filter(chipTest[chip]);

  const overSla = queue.filter((c) => c.over_sla).length;
  const avgWait = queue.length ? queue.reduce((sum, c) => sum + c.waiting_hours, 0) / queue.length : 0;
  const today = new Date().toDateString();
  const approvedToday = (approved.data?.items ?? []).filter((p) => p.approved_at && new Date(p.approved_at).toDateString() === today).length;

  // claim the oldest application nobody has picked up
  async function claim() {
    const next = queue.find((c) => c.verification_status === "SUBMITTED");
    if (!next) {
      setMessage("No unclaimed application in the queue");
      return;
    }
    try {
      await api(`/admin/professionals/${next.id}/start-review`, { method: "POST" });
      setMessage(`${next.name}'s application is now yours`);
      reload();
    } catch (e) {
      setMessage(e instanceof ApiError ? e.message : "Could not claim the application.");
    }
  }

  return (
    <>
      <PageHeader
        title="Verification Queue"
        text="Review professional applications"
        actions={
          <button type="button" onClick={claim} className={buttonClass("primary")}>
            Claim application
          </button>
        }
      />

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        <StatCard label="In queue" value={String(queue.length)} note={`${overSla} over 48h`} icon="file" tone="amber" />
        <StatCard label="Avg waiting time" value={`${avgWait.toFixed(1)} h`} icon="chart" tone="green" />
        <StatCard label="Approved today" value={String(approvedToday)} icon="shield" tone="green" />
      </div>

      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search applicant"
        filters={Object.keys(chipTest)}
        active={chip}
        onFilter={setChip}
      />

      {error && (
        <div className="mb-4">
          <InfoNote tone="red">{error.message}</InfoNote>
        </div>
      )}

      <Card className="mb-4">
        <DataTable
          rows={rows}
          rowKey={(c) => c.id}
          emptyTitle={loading ? "Loading applications" : "No results"}
          empty={loading ? "Please wait a moment." : "No application matches this search. Try another name or filter."}
          columns={[
            {
              label: "Applicant",
              cell: (c) => (
                <>
                  <RowLink href={`/admin/verification/${c.id}`}>{c.name}</RowLink>
                  <span className="block text-[12px] text-muted">{c.phone}</span>
                </>
              ),
            },
            { label: "Category", cell: (c) => skillNames(c) },
            {
              label: "Submitted",
              cell: (c) => (c.over_sla ? <span className="font-semibold text-[#b42318]">{timeAgo(c.submitted_at)}</span> : timeAgo(c.submitted_at)),
            },
            { label: "Waiting", cell: (c) => `${c.waiting_hours} h` },
            { label: "Reviewer", cell: (c) => (!c.reviewer_id ? "Unassigned" : c.reviewer_id === me ? "You" : "Another reviewer") },
            { label: "Status", cell: (c) => <Pill tone={caseStatusTone[caseStatus(c.verification_status)]}>{caseStatus(c.verification_status)}</Pill> },
          ]}
        />
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={auditActivity(activity.data?.items ?? [])} />
        </Card>
        <Card title="Related records">
          <ActivityList items={proRelated} />
        </Card>
      </div>

      {message && (
        <div
          role="status"
          className="fixed right-4 bottom-4 z-[70] rounded-2xl bg-ink px-4 py-3 text-[13.5px] font-medium text-white shadow-[0_16px_40px_rgba(11,31,58,0.3)] sm:right-6 sm:bottom-6"
        >
          {message}
        </div>
      )}
    </>
  );
}
