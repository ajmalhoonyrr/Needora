"use client";

import { useEffect, useState } from "react";
import { TextField, SelectField } from "@/components/ui/FormFields";
import { Modal } from "@/components/admin/interactive";
import { buttonClass } from "@/components/admin/ui";
import AdminIcon from "@/components/admin/AdminIcon";
import { InfoNote } from "@/components/admin/ui";
import { api, ApiError } from "@/lib/admin-api";
import { inviteRoles, roleCodes } from "@/data/admin-staff";

type Errors = { fullName?: string; phone?: string; role?: string };

// Shared by AM-02 (modal on A-18) and the A-51 page. Staff sign in with their phone + OTP,
// so the backend needs phone, full name and role.
export function InviteForm({
  id,
  defaultRole,
  onSent,
  children,
}: {
  id: string;
  defaultRole?: string;
  onSent: (name: string) => void;
  children?: React.ReactNode;
}) {
  const [errors, setErrors] = useState<Errors>({});
  const [serverError, setServerError] = useState("");

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = e.currentTarget;
    const data = Object.fromEntries(new FormData(form)) as Record<string, string>;

    const newErrors: Errors = {};
    if (data.fullName.trim().length < 3) newErrors.fullName = "Enter the person's full name.";
    if (data.phone.replace(/\D/g, "").length < 10) newErrors.phone = "Enter a valid mobile number.";
    if (!data.role) newErrors.role = "Choose a role.";
    setErrors(newErrors);
    setServerError("");

    const firstError = Object.keys(newErrors)[0];
    if (firstError) {
      document.getElementById(firstError)?.focus();
      return;
    }

    try {
      await api("/admin/staff", { body: { phone: data.phone.trim(), full_name: data.fullName.trim(), role: roleCodes[data.role] } });
      form.reset();
      onSent(data.fullName.trim());
    } catch (err) {
      setServerError(err instanceof ApiError ? err.message : "Could not add the staff member.");
    }
  }

  return (
    <form
      id={id}
      noValidate
      onSubmit={handleSubmit}
      onChange={(e) => {
        const field = (e.target as { name?: string }).name as keyof Errors;
        if (errors[field]) setErrors({ ...errors, [field]: undefined });
      }}
      className="flex flex-col gap-4"
    >
      {serverError && <InfoNote tone="red">{serverError}</InfoNote>}
      <TextField label="Full name" name="fullName" autoComplete="off" error={errors.fullName} />
      <TextField label="Phone" name="phone" type="tel" inputMode="tel" autoComplete="off" placeholder="03XX XXXXXXX" error={errors.phone} />
      <SelectField label="Role" name="role" placeholder="Select role" options={inviteRoles} defaultValue={defaultRole} error={errors.role} />
      {children}
    </form>
  );
}

// small confirmation shown after the modal closes
function SentToast({ message, onDone }: { message: string; onDone: () => void }) {
  useEffect(() => {
    const timer = setTimeout(onDone, 3200);
    return () => clearTimeout(timer);
  }, [onDone]);
  return (
    <div role="status" className="fixed right-4 bottom-4 z-[70] rounded-2xl bg-ink px-4 py-3 text-[13.5px] font-medium text-white shadow-[0_16px_40px_rgba(11,31,58,0.3)] sm:right-6 sm:bottom-6">
      {message}
    </div>
  );
}

// AM-02 Invite staff modal
export function InviteStaffButton({ onAdded }: { onAdded?: () => void }) {
  const [open, setOpen] = useState(false);
  const [toast, setToast] = useState("");

  return (
    <>
      <button type="button" onClick={() => setOpen(true)} className={buttonClass("primary")}>
        <AdminIcon name="users" className="size-4" />
        Invite staff
      </button>
      <Modal open={open} onClose={() => setOpen(false)} title="Invite staff member" text="They sign in to the portal with this phone number and a one-time code.">
        {open && (
          <InviteForm
            id="invite-modal-form"
            onSent={(name) => {
              setOpen(false);
              setToast(`${name} added to staff`);
              onAdded?.();
            }}
          >
            <div className="mt-1 flex justify-end gap-2.5">
              <button type="button" onClick={() => setOpen(false)} className={buttonClass("ghost")}>
                Cancel
              </button>
              <button type="submit" className={buttonClass("primary")}>
                Send invitation
              </button>
            </div>
          </InviteForm>
        )}
      </Modal>
      {toast && <SentToast message={toast} onDone={() => setToast("")} />}
    </>
  );
}
