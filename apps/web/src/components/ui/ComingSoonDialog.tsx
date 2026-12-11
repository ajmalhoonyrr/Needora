"use client";

import { useEffect, useId, useRef } from "react";

type Props = {
  open: boolean;
  onClose: () => void;
  title: string;
  text: string;
  children?: React.ReactNode; // optional extra line, e.g. an email link
};

// Shown for things that only work once the app / backend is live.
// Uses the native <dialog>, so Escape and focus handling come for free.
export default function ComingSoonDialog({ open, onClose, title, text, children }: Props) {
  const ref = useRef<HTMLDialogElement>(null);
  // unique per dialog, the download page has two of these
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
      // a click on the dark area (the dialog itself, not the card) closes it
      onClick={(e) => e.target === e.currentTarget && onClose()}
      aria-labelledby={titleId}
      className="m-auto w-[calc(100%-2rem)] max-w-[420px] scale-95 rounded-3xl bg-white p-0 opacity-0 shadow-[0_24px_60px_-12px_rgba(10,31,64,0.35)] transition-[opacity,scale,display,overlay] transition-discrete duration-200 backdrop:bg-ink/45 backdrop:backdrop-blur-[3px] open:scale-100 open:opacity-100 starting:open:scale-95 starting:open:opacity-0"
    >
      <div className="relative px-7 pt-9 pb-7 text-center sm:px-9">
        <button
          type="button"
          onClick={onClose}
          aria-label="Close"
          className="absolute top-4 right-4 flex size-9 items-center justify-center rounded-full text-muted outline-none transition-colors hover:bg-canvas hover:text-ink focus-visible:ring-2 focus-visible:ring-brand/30"
        >
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true">
            <path d="M6 6l12 12M18 6L6 18" />
          </svg>
        </button>

        <span className="mx-auto flex size-16 items-center justify-center rounded-2xl bg-brand-gradient text-white shadow-[0_10px_24px_-8px_rgba(0,109,252,0.6)]">
          <svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
            <path d="M12 15l-3-3a22 22 0 0 1 2-3.95A12.88 12.88 0 0 1 22 2c0 2.72-.78 7.5-6 11a22.35 22.35 0 0 1-4 2z" />
            <path d="M9 12H4s.55-3.03 2-4c1.62-1.08 5 0 5 0M12 15v5s3.03-.55 4-2c1.08-1.62 0-5 0-5" />
            <path d="M4.5 16.5c-1.5 1.26-2 5-2 5s3.74-.5 5-2c.71-.84.7-2.13-.09-2.91a2.18 2.18 0 0 0-2.91-.09z" />
          </svg>
        </span>

        <span className="mt-5 inline-block rounded-full bg-brand-soft px-3 py-1 text-xs font-semibold tracking-wide text-brand-ink uppercase">
          Coming soon
        </span>
        <h2 id={titleId} className="mt-3 font-display text-[22px] leading-8 font-bold text-balance text-ink">
          {title}
        </h2>
        <p className="mt-2 text-[15px] leading-6 text-muted">{text}</p>
        {children && <div className="mt-3 text-[15px] text-muted">{children}</div>}

        <button
          type="button"
          onClick={onClose}
          autoFocus
          className="mt-6 w-full rounded-xl bg-brand-gradient px-6 py-3.5 text-[15px] font-semibold text-white outline-none transition hover:opacity-95 focus-visible:ring-4 focus-visible:ring-brand/25"
        >
          Got it
        </button>
      </div>
    </dialog>
  );
}
