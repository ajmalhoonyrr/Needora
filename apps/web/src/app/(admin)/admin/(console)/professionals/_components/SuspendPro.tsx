"use client";

import { useEffect, useState } from "react";
import { Modal } from "@/components/admin/interactive";
import { buttonClass } from "@/components/admin/ui";
import { SelectField, TextArea } from "@/components/ui/FormFields";
import { suspendReasons } from "@/data/admin-pros";
import { api, ApiError } from "@/lib/admin-api";

type Errors = { reason?: string; note?: string; server?: string };

// AM-05 Suspend professional. Reason and note go to the audit log.
export default function SuspendPro({ id, name, onDone }: { id: string; name: string; onDone: () => void }) {
  const [open, setOpen] = useState(false);
  const [errors, setErrors] = useState<Errors>({});
  const [busy, setBusy] = useState(false);
  const [done, setDone] = useState("");

  // hide the confirmation after a few seconds
  useEffect(() => {
    if (!done) return;
    const timer = setTimeout(() => setDone(""), 3200);
    return () => clearTimeout(timer);
  }, [done]);

  function close() {
    setOpen(false);
    setErrors({});
  }

  async function submit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = new FormData(e.currentTarget);
    const reason = String(form.get("reason") ?? "");
    const note = String(form.get("note") ?? "").trim();
    const next: Errors = {};
    if (!reason) next.reason = "Choose a reason.";
    if (note.length < 5) next.note = "Add a few details for the audit log.";
    setErrors(next);
    if (Object.keys(next).length > 0) return;

    setBusy(true);
    try {
      await api(`/admin/professionals/${id}/decision`, {
        body: { decision: "SUSPEND", reason: `${reason}: ${note}`.slice(0, 300) },
      });
      close();
      setDone(`${name} suspended`);
      onDone();
    } catch (err) {
      setErrors({ server: err instanceof ApiError ? err.message : "Something went wrong. Please try again." });
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <button type="button" onClick={() => setOpen(true)} className={buttonClass("danger")}>
        Suspend
      </button>

      <Modal
        open={open}
        onClose={close}
        title="Suspend professional"
        text="The professional will stop receiving requests. This is logged and can be reversed."
      >
        <form noValidate onSubmit={submit} className="flex flex-col gap-4">
          <SelectField label="Reason" name="reason" placeholder="Select a reason" options={suspendReasons} error={errors.reason} />
          <TextArea label="Note" name="note" rows={3} placeholder="Add details" error={errors.note} />
          {errors.server && (
            <p role="alert" className="text-[13px] text-[#d92d20]">
              {errors.server}
            </p>
          )}
          <div className="mt-1 flex justify-end gap-2.5">
            <button type="button" onClick={close} className={buttonClass("ghost")}>
              Cancel
            </button>
            <button type="submit" disabled={busy} className={buttonClass("danger")}>
              Suspend
            </button>
          </div>
        </form>
      </Modal>

      {done && (
        <div
          role="status"
          className="fixed right-4 bottom-4 z-[70] rounded-2xl bg-ink px-4 py-3 text-[13.5px] font-medium text-white shadow-[0_16px_40px_rgba(11,31,58,0.3)] sm:right-6 sm:bottom-6"
        >
          {done}
        </div>
      )}
    </>
  );
}
