"use client";

import { useEffect, useState } from "react";
import { TextField, SelectField } from "@/components/ui/FormFields";
import { Modal } from "@/components/admin/interactive";
import { buttonClass } from "@/components/admin/ui";
import AdminIcon from "@/components/admin/AdminIcon";
import { inviteRoles } from "@/data/admin-staff";

type Errors = { fullName?: string; email?: string; role?: string };

// Shared by AM-02 (modal on A-18) and the A-51 page. The page also asks for a full name.
export function InviteForm({
  id,
  withName = false,
  defaultRole,
  onSent,
  children,
}: {
  id: string;
  withName?: boolean;
  defaultRole?: string;
  onSent: (email: string) => void;
  children?: React.ReactNode;
}) {
  const [errors, setErrors] = useState<Errors>({});

  function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = e.currentTarget;
    const data = Object.fromEntries(new FormData(form)) as Record<string, string>;

    const newErrors: Errors = {};
    if (withName && data.fullName.trim().length < 3) newErrors.fullName = "Enter the person's full name.";
    if (!/^\S+@\S+\.\S+$/.test(data.email.trim())) newErrors.email = "Enter a valid email address.";
    if (!data.role) newErrors.role = "Choose a role.";
    setErrors(newErrors);

    const firstError = Object.keys(newErrors)[0];
    if (firstError) {
      document.getElementById(firstError)?.focus();
      return;
    }

    // TODO: POST /api/v1/admin/staff/invitations once the backend is ready
    form.reset();
    onSent(data.email.trim());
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
      {withName && <TextField label="Full name" name="fullName" autoComplete="off" error={errors.fullName} />}
      <TextField label="Email" name="email" type="email" autoComplete="off" placeholder="name@company.com" error={errors.email} />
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
export function InviteStaffButton() {
  const [open, setOpen] = useState(false);
  const [toast, setToast] = useState("");

  return (
    <>
      <button type="button" onClick={() => setOpen(true)} className={buttonClass("primary")}>
        <AdminIcon name="users" className="size-4" />
        Invite staff
      </button>
      <Modal open={open} onClose={() => setOpen(false)} title="Invite staff member" text="They will receive an email invitation to set up their account.">
        {open && (
          <InviteForm
            id="invite-modal-form"
            onSent={(email) => {
              setOpen(false);
              setToast(`Invitation sent to ${email}`);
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
