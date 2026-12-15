"use client";

import { useEffect, useId, useState } from "react";
import { buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { inputClass } from "@/components/ui/FormFields";
import AdminIcon, { type IconName } from "@/components/admin/AdminIcon";
import { ApiError } from "@/lib/admin-api";

// Same look as ConfirmAction, but it waits for the API call.
// onConfirm gets the typed text and returns the toast message.
export default function ReasonButton({
  label,
  title,
  text = "This action is recorded in the audit log. A reason is required.",
  field = "Reason",
  confirmLabel = "Confirm",
  variant = "ghost",
  icon,
  small,
  onConfirm,
}: {
  label: string;
  title: string;
  text?: string;
  field?: string;
  confirmLabel?: string;
  variant?: "primary" | "ghost" | "danger";
  icon?: IconName;
  small?: boolean;
  onConfirm: (reason: string) => Promise<string>;
}) {
  const [open, setOpen] = useState(false);
  const [reason, setReason] = useState("");
  const [error, setError] = useState("");
  const [saving, setSaving] = useState(false);
  const [toast, setToast] = useState("");
  const reasonId = useId();

  useEffect(() => {
    if (!toast) return;
    const timer = setTimeout(() => setToast(""), 3200);
    return () => clearTimeout(timer);
  }, [toast]);

  async function confirm() {
    if (reason.trim().length < 5) {
      setError("Please write a short reason (at least 5 characters).");
      return;
    }
    setSaving(true);
    try {
      const message = await onConfirm(reason.trim());
      setOpen(false);
      setReason("");
      setToast(message);
    } catch (e) {
      setError(e instanceof ApiError ? e.message : "Something went wrong. Please try again.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <>
      <button type="button" onClick={() => setOpen(true)} className={buttonClass(variant, small)}>
        {icon && <AdminIcon name={icon} className="size-4" />}
        {label}
      </button>
      <Modal open={open} onClose={() => setOpen(false)} title={title} text={text}>
        <label htmlFor={reasonId} className="text-[13px] font-medium text-ink">
          {field}
        </label>
        <textarea
          id={reasonId}
          rows={3}
          value={reason}
          onChange={(e) => {
            setReason(e.target.value);
            setError("");
          }}
          placeholder={`Enter a ${field.toLowerCase()}`}
          aria-invalid={Boolean(error) || undefined}
          aria-describedby={error ? `${reasonId}-error` : undefined}
          className={`${inputClass} mt-1.5 resize-none ${error ? "border-[#d92d20] bg-white" : "border-line bg-[#f8fafd]"}`}
        />
        {error && (
          <p id={`${reasonId}-error`} className="mt-1.5 text-[13px] text-[#d92d20]">
            {error}
          </p>
        )}
        <div className="mt-5 flex justify-end gap-2.5">
          <button type="button" onClick={() => setOpen(false)} className={buttonClass("ghost")}>
            Cancel
          </button>
          <button type="button" onClick={confirm} disabled={saving} className={buttonClass(variant === "danger" ? "danger" : "primary")}>
            {saving ? "Saving..." : confirmLabel}
          </button>
        </div>
      </Modal>
      {toast && (
        <div
          role="status"
          className="fixed right-4 bottom-4 z-[70] rounded-2xl bg-ink px-4 py-3 text-[13.5px] font-medium text-white shadow-[0_16px_40px_rgba(11,31,58,0.3)] sm:right-6 sm:bottom-6"
        >
          {toast}
        </div>
      )}
    </>
  );
}
