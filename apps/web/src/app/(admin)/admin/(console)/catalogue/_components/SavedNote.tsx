// Green line shown under a form after a valid save.
export default function SavedNote({ children }: { children: React.ReactNode }) {
  return (
    <p role="status" className="flex items-start gap-2.5 rounded-xl bg-[#e8f7f0] px-3.5 py-3 text-[13px] leading-5 text-[#027a50]">
      <svg viewBox="0 0 24 24" className="mt-px size-4 shrink-0" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="m5 12 5 5L20 7" />
      </svg>
      <span>{children}</span>
    </p>
  );
}
