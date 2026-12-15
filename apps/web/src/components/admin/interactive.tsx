"use client";

import { useEffect, useId, useRef, useState } from "react";
import AdminIcon, { type IconName } from "./AdminIcon";
import { buttonClass } from "./ui";
import { inputClass } from "@/components/ui/FormFields";

// Interactive pieces of the admin kit: dialogs, toasts, toggles, tabs and filters.
// Nothing here talks to a server yet; actions only confirm on screen.

function Toast({ message, onDone }: { message: string; onDone: () => void }) {
  useEffect(() => {
    const timer = setTimeout(onDone, 3200);
    return () => clearTimeout(timer);
  }, [onDone]);
  return (
    <div
      role="status"
      className="fixed right-4 bottom-4 z-[70] flex items-center gap-2.5 rounded-2xl bg-ink px-4 py-3 text-[13.5px] font-medium text-white shadow-[0_16px_40px_rgba(11,31,58,0.3)] sm:right-6 sm:bottom-6"
    >
      <span className="flex size-6 items-center justify-center rounded-full bg-[#019762]">
        <svg viewBox="0 0 24 24" className="size-3.5" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
          <path d="m5 12 5 5L20 7" />
        </svg>
      </span>
      {message}
    </div>
  );
}

export function Modal({
  open,
  onClose,
  title,
  text,
  wide,
  children,
}: {
  open: boolean;
  onClose: () => void;
  title: string;
  text?: string;
  wide?: boolean;
  children: React.ReactNode;
}) {
  const ref = useRef<HTMLDialogElement>(null);
  const titleId = useId();

  useEffect(() => {
    const dialog = ref.current;
    if (!dialog) return;
    if (open && !dialog.open) dialog.showModal();
    if (!open && dialog.open) dialog.close();
  }, [open]);

  return (
    <dialog
      ref={ref}
      onClose={onClose}
      onClick={(e) => e.target === e.currentTarget && onClose()}
      aria-labelledby={titleId}
      className={`m-auto w-[calc(100%-2rem)] rounded-3xl bg-white p-0 shadow-[0_24px_60px_-12px_rgba(10,31,64,0.35)] backdrop:bg-ink/45 ${wide ? "max-w-[640px]" : "max-w-[520px]"}`}
    >
      <div className="p-6 sm:p-7">
        <div className="flex items-start justify-between gap-4">
          <h2 id={titleId} className="font-display text-xl font-semibold text-ink">
            {title}
          </h2>
          <button type="button" onClick={onClose} aria-label="Close" className="-mt-1 -mr-1 flex size-9 items-center justify-center rounded-full text-muted hover:bg-canvas">
            <AdminIcon name="close" className="size-[18px]" />
          </button>
        </div>
        {text && <p className="mt-2 text-[14px] leading-6 text-muted">{text}</p>}
        <div className="mt-5">{children}</div>
      </div>
    </dialog>
  );
}

// AM-01: every sensitive action asks for a reason, which goes to the audit log.
export function ConfirmAction({
  label,
  title,
  text = "This action is recorded in the audit log. A reason is required.",
  done,
  variant = "ghost",
  icon,
  small,
  confirmLabel = "Confirm",
  onConfirm,
}: {
  label: string;
  title: string;
  text?: string;
  done: string;
  variant?: "primary" | "ghost" | "danger";
  icon?: IconName;
  small?: boolean;
  confirmLabel?: string;
  // optional server call; if it throws, its message is shown and the dialog stays open
  onConfirm?: (reason: string) => Promise<unknown> | unknown;
}) {
  const [open, setOpen] = useState(false);
  const [reason, setReason] = useState("");
  const [error, setError] = useState(false);
  const [serverError, setServerError] = useState("");
  const [busy, setBusy] = useState(false);
  const [toast, setToast] = useState("");
  const reasonId = useId();

  async function confirm() {
    if (reason.trim().length < 5) {
      setError(true);
      return;
    }
    if (onConfirm) {
      setBusy(true);
      setServerError("");
      try {
        await onConfirm(reason.trim());
      } catch (e) {
        setServerError(e instanceof Error ? e.message : "Something went wrong. Please try again.");
        return;
      } finally {
        setBusy(false);
      }
    }
    setOpen(false);
    setReason("");
    setToast(done);
  }

  return (
    <>
      <button type="button" onClick={() => setOpen(true)} className={buttonClass(variant, small)}>
        {icon && <AdminIcon name={icon} className="size-4" />}
        {label}
      </button>
      <Modal open={open} onClose={() => setOpen(false)} title={title} text={text}>
        <label htmlFor={reasonId} className="text-[13px] font-medium text-ink">
          Reason
        </label>
        <textarea
          id={reasonId}
          rows={3}
          value={reason}
          onChange={(e) => {
            setReason(e.target.value);
            setError(false);
          }}
          placeholder="Enter a reason"
          aria-invalid={error || undefined}
          aria-describedby={error ? `${reasonId}-error` : undefined}
          className={`${inputClass} mt-1.5 resize-none ${error ? "border-[#d92d20] bg-white" : "border-line bg-[#f8fafd]"}`}
        />
        {error && (
          <p id={`${reasonId}-error`} className="mt-1.5 text-[13px] text-[#d92d20]">
            Please write a short reason (at least 5 characters).
          </p>
        )}
        {serverError && (
          <p role="alert" className="mt-1.5 text-[13px] text-[#d92d20]">
            {serverError}
          </p>
        )}
        <div className="mt-5 flex justify-end gap-2.5">
          <button type="button" onClick={() => setOpen(false)} className={buttonClass("ghost")}>
            Cancel
          </button>
          <button type="button" onClick={confirm} disabled={busy} className={buttonClass(variant === "danger" ? "danger" : "primary")}>
            {confirmLabel}
          </button>
        </div>
      </Modal>
      {toast && <Toast message={toast} onDone={() => setToast("")} />}
    </>
  );
}

// simple button that just confirms with a toast (save draft, export, send test...)
export function ToastButton({
  label,
  message,
  variant = "ghost",
  icon,
  small,
}: {
  label: string;
  message: string;
  variant?: "primary" | "ghost" | "danger";
  icon?: IconName;
  small?: boolean;
}) {
  const [toast, setToast] = useState("");
  return (
    <>
      <button type="button" onClick={() => setToast(message)} className={buttonClass(variant, small)}>
        {icon && <AdminIcon name={icon} className="size-4" />}
        {label}
      </button>
      {toast && <Toast message={toast} onDone={() => setToast("")} />}
    </>
  );
}

export function Toggle({
  label,
  text,
  defaultOn = false,
  checked,
  onChange,
}: {
  label: string;
  text?: string;
  defaultOn?: boolean;
  // pass checked + onChange to control it from the page
  checked?: boolean;
  onChange?: (on: boolean) => void;
}) {
  const [own, setOwn] = useState(defaultOn);
  const on = checked ?? own;
  function setOn(next: boolean) {
    setOwn(next);
    onChange?.(next);
  }
  return (
    <div className="flex items-center justify-between gap-4 py-3">
      <div>
        <p className="text-[13.5px] font-medium text-ink">{label}</p>
        {text && <p className="text-[12.5px] text-muted">{text}</p>}
      </div>
      <button
        type="button"
        role="switch"
        aria-checked={on}
        aria-label={label}
        onClick={() => setOn(!on)}
        className={`relative h-6 w-11 shrink-0 rounded-full transition-colors ${on ? "bg-brand" : "bg-[#cfd8e6]"}`}
      >
        <span className={`absolute top-0.5 left-0.5 size-5 rounded-full bg-white shadow transition-transform ${on ? "translate-x-5" : ""}`} />
      </button>
    </div>
  );
}

export function Tabs({ items }: { items: { label: string; content: React.ReactNode }[] }) {
  const [active, setActive] = useState(0);
  const id = useId();
  return (
    <div>
      <div role="tablist" className="mb-4 flex gap-1 overflow-x-auto rounded-xl bg-[#eaf0f8] p-1">
        {items.map((item, i) => (
          <button
            key={item.label}
            type="button"
            role="tab"
            id={`${id}-tab-${i}`}
            aria-selected={active === i}
            aria-controls={`${id}-panel-${i}`}
            onClick={() => setActive(i)}
            className={`rounded-lg px-4 py-2 text-[13px] font-semibold whitespace-nowrap transition ${
              active === i ? "bg-white text-ink shadow-[0_2px_6px_rgba(11,31,58,0.1)]" : "text-muted hover:text-ink"
            }`}
          >
            {item.label}
          </button>
        ))}
      </div>
      {items.map((item, i) => (
        <div key={item.label} role="tabpanel" id={`${id}-panel-${i}`} aria-labelledby={`${id}-tab-${i}`} hidden={active !== i}>
          {item.content}
        </div>
      ))}
    </div>
  );
}

// search box + filter chips used on top of list screens
export function FilterBar({
  query,
  onQuery,
  placeholder,
  filters,
  active,
  onFilter,
}: {
  query: string;
  onQuery: (value: string) => void;
  placeholder: string;
  filters?: string[];
  active?: string;
  onFilter?: (value: string) => void;
}) {
  return (
    <div className="mb-4 flex flex-col gap-3 md:flex-row md:items-center">
      <label className="flex flex-1 items-center gap-2.5 rounded-xl border-[1.5px] border-[#d5deef] bg-white px-4 py-2.5 focus-within:border-brand">
        <svg viewBox="0 0 24 24" className="size-[18px] text-muted" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true">
          <circle cx="11" cy="11" r="7" />
          <path d="m20 20-3.5-3.5" />
        </svg>
        <input
          type="search"
          value={query}
          onChange={(e) => onQuery(e.target.value)}
          placeholder={placeholder}
          aria-label={placeholder}
          className="w-full bg-transparent text-[13.5px] text-ink outline-none placeholder:text-[#8a99b2]"
        />
      </label>
      {filters && (
        <div className="flex gap-2 overflow-x-auto">
          {filters.map((f) => (
            <button
              key={f}
              type="button"
              aria-pressed={active === f}
              onClick={() => onFilter?.(f)}
              className={`rounded-xl px-4 py-2.5 text-[13px] font-medium whitespace-nowrap transition ${
                active === f ? "bg-brand text-white" : "border-[1.5px] border-[#d5deef] bg-white text-ink hover:border-brand/40"
              }`}
            >
              {f}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}

// filter rows by text + one chip; "All" shows everything
export function useListFilter<T>(rows: T[], text: (row: T) => string, chip?: (row: T) => string) {
  const [query, setQuery] = useState("");
  const [filter, setFilter] = useState("All");
  const q = query.trim().toLowerCase();
  const filtered = rows.filter(
    (row) => (!q || text(row).toLowerCase().includes(q)) && (filter === "All" || !chip || chip(row) === filter),
  );
  return { query, setQuery, filter, setFilter, filtered };
}
