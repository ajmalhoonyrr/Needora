"use client";

import { useState } from "react";
import { buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { TextField } from "@/components/ui/FormFields";
import { api, ApiError } from "@/lib/admin-api";

// Saves the person in Support > Website messages so the team can call. There is no SMS service yet.
export default function InvitePro() {
  const [open, setOpen] = useState(false);
  const [error, setError] = useState("");
  const [done, setDone] = useState("");

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = new FormData(e.currentTarget);
    const name = String(form.get("name")).trim();
    const phone = String(form.get("phone")).trim();
    setError("");
    try {
      await api("/admin/professionals/invite", { body: { phone, name: name || null } });
      setDone(`${name || phone} is saved under Support, Website messages. Call them to invite them.`);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Could not save the invite.");
    }
  }

  return (
    <>
      <button
        type="button"
        onClick={() => {
          setDone("");
          setError("");
          setOpen(true);
        }}
        className={buttonClass("primary")}
      >
        Invite professional
      </button>
      <Modal open={open} onClose={() => setOpen(false)} title="Invite professional" text="SMS is not connected yet, so the team calls the people saved here.">
        {done ? (
          <div className="flex flex-col gap-4">
            <p role="status" className="text-[13.5px] text-ink">
              {done}
            </p>
            <button type="button" onClick={() => setOpen(false)} className={`${buttonClass("primary")} self-end`}>
              Close
            </button>
          </div>
        ) : (
          <form onSubmit={handleSubmit} noValidate className="flex flex-col gap-4">
            <TextField label="Full name" name="name" />
            <TextField label="Mobile number" name="phone" type="tel" placeholder="03xx xxxxxxx" error={error} />
            <div className="flex justify-end gap-2.5">
              <button type="button" onClick={() => setOpen(false)} className={buttonClass("ghost")}>
                Cancel
              </button>
              <button type="submit" className={buttonClass("primary")}>
                Save
              </button>
            </div>
          </form>
        )}
      </Modal>
    </>
  );
}
