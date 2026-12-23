"use client";

import { useState } from "react";
import { PageHeader, ButtonLink, Card, DataTable, Pill, InfoNote, buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { TextField, TextArea } from "@/components/ui/FormFields";
import { api, useAdminData, ApiError } from "@/lib/admin-api";
import type { Candidate, JobDetail } from "@/data/admin-jobs";

// A-36 Manual dispatch. "Assign" opens the AM-04 reassign modal.
export default function DispatchBoard({ job }: { job: JobDetail }) {
  const jobId = job.code;
  const [open, setOpen] = useState(false);
  const [error, setError] = useState("");
  const [done, setDone] = useState("");
  const [busy, setBusy] = useState(false);
  const list = useAdminData<{ items: Candidate[] }>(`/admin/jobs/${job.id}/candidates`, ["job."]);
  const candidates = list.data?.items ?? [];

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = new FormData(e.currentTarget);
    const name = String(form.get("professional") ?? "").trim();
    const note = String(form.get("note") ?? "").trim();
    const pick = candidates.find((c) => c.name.toLowerCase() === name.toLowerCase());

    if (!pick) {
      setError("Choose a professional from the candidates list.");
      document.getElementById("professional")?.focus();
      return;
    }

    setBusy(true);
    try {
      await api(`/admin/jobs/${job.id}/dispatch`, { body: { professional_id: pick.id, reason: note || "Sent by operations" } });
      setOpen(false);
      setDone(`${jobId} sent to ${pick.name}. The job is booked once they accept it.`);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Could not send the job. Please try again.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <PageHeader
        title="Manual Dispatch"
        text="Send this job to another professional"
        back={{ href: `/admin/jobs/${job.id}`, label: jobId }}
        actions={
          <>
            <ButtonLink href={`/admin/jobs/${job.id}`}>Cancel</ButtonLink>
            <button
              type="button"
              onClick={() => {
                setError("");
                setOpen(true);
              }}
              className={buttonClass("primary")}
            >
              Assign
            </button>
          </>
        }
      />

      {done && (
        <div role="status" className="mb-4">
          <InfoNote tone="green">{done}</InfoNote>
        </div>
      )}

      {list.error && (
        <div className="mb-4">
          <InfoNote tone="red">{list.error.message}</InfoNote>
        </div>
      )}

      <Card title="Candidates">
        <DataTable
          rows={candidates}
          rowKey={(c) => c.id}
          emptyTitle={list.loading ? "Loading candidates" : "No candidates"}
          empty={list.loading ? "Finding professionals for this job." : "No professional covers this category and area yet."}
          columns={[
            { label: "Professional", cell: (c) => <span className="font-semibold text-ink">{c.name}</span> },
            { label: "Distance", cell: (c) => (c.distance_km == null ? "-" : `${c.distance_km} km`) },
            { label: "Match score", cell: (c) => (c.score == null ? "-" : Math.round(c.score)) },
            { label: "Rating", cell: (c) => (c.rating ? c.rating.toFixed(1) : "New") },
            { label: "Availability", cell: (c) => <Pill tone={c.is_online ? "green" : "amber"}>{c.is_online ? "Online" : "Offline"}</Pill> },
          ]}
        />
      </Card>

      <div className="mt-4">
        <InfoNote>Dispatch is logged with reason in the audit trail.</InfoNote>
      </div>

      {/* AM-04 Reassign job */}
      <Modal open={open} onClose={() => setOpen(false)} title="Reassign job" text="Select another eligible professional for this job.">
        <form noValidate onSubmit={handleSubmit} className="flex flex-col gap-4">
          <TextField
            label="Professional"
            name="professional"
            placeholder="Search professionals"
            list="candidate-names"
            autoComplete="off"
            error={error}
            onChange={() => error && setError("")}
          />
          <datalist id="candidate-names">
            {candidates.map((c) => (
              <option key={c.id} value={c.name} />
            ))}
          </datalist>
          <TextArea label="Note" name="note" rows={3} placeholder="Optional note" />
          <div className="flex justify-end gap-2.5">
            <button type="button" onClick={() => setOpen(false)} className={buttonClass("ghost")}>
              Cancel
            </button>
            <button type="submit" disabled={busy} className={buttonClass("primary")}>
              Reassign
            </button>
          </div>
        </form>
      </Modal>
    </>
  );
}
