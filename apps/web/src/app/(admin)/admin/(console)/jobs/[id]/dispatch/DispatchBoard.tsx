"use client";

import { useState } from "react";
import { PageHeader, ButtonLink, Card, DataTable, Pill, InfoNote, buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { TextField, TextArea } from "@/components/ui/FormFields";
import { candidates } from "@/data/admin-jobs";

// A-36 Manual dispatch. "Assign" opens the AM-04 reassign modal.
export default function DispatchBoard({ jobId }: { jobId: string }) {
  const [open, setOpen] = useState(false);
  const [error, setError] = useState("");
  const [done, setDone] = useState("");

  function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const name = String(new FormData(e.currentTarget).get("professional") ?? "").trim();
    const pick = candidates.find((c) => c.name.toLowerCase() === name.toLowerCase());

    if (!pick) {
      setError("Choose a professional from the candidates list.");
      document.getElementById("professional")?.focus();
      return;
    }
    if (!pick.free) {
      setError(`${pick.name} is busy right now. Choose a free professional.`);
      document.getElementById("professional")?.focus();
      return;
    }

    // TODO: POST /api/v1/admin/jobs/{id}/actions with type "reassign"
    setOpen(false);
    setDone(`${jobId} reassigned to ${pick.name}.`);
  }

  return (
    <>
      <PageHeader
        title="Manual Dispatch"
        text="Send this job to another professional"
        back={{ href: `/admin/jobs/${jobId}`, label: jobId }}
        actions={
          <>
            <ButtonLink href={`/admin/jobs/${jobId}`}>Cancel</ButtonLink>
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

      <Card title="Candidates">
        <DataTable
          rows={candidates}
          rowKey={(c) => c.name}
          columns={[
            { label: "Professional", cell: (c) => <span className="font-semibold text-ink">{c.name}</span> },
            { label: "Distance", cell: (c) => c.distance },
            { label: "Trust", cell: (c) => c.trust },
            { label: "Response", cell: (c) => c.response },
            { label: "Availability", cell: (c) => <Pill tone={c.free ? "green" : "amber"}>{c.free ? "Free" : "Busy"}</Pill> },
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
              <option key={c.name} value={c.name} />
            ))}
          </datalist>
          <TextArea label="Note" name="note" rows={3} placeholder="Optional note" />
          <div className="flex justify-end gap-2.5">
            <button type="button" onClick={() => setOpen(false)} className={buttonClass("ghost")}>
              Cancel
            </button>
            <button type="submit" className={buttonClass("primary")}>
              Reassign
            </button>
          </div>
        </form>
      </Modal>
    </>
  );
}
