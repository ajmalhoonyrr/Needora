import Link from "next/link";

// Plain box at the end of help articles and legal documents.
export default function ContactBox({ title, text }: { title: string; text: string }) {
  return (
    <div className="flex flex-col gap-4 rounded-2xl border border-line bg-canvas p-5 sm:flex-row sm:items-center sm:justify-between md:p-6">
      <div>
        <p className="font-display text-base font-semibold text-ink">{title}</p>
        <p className="mt-1 text-sm text-muted">{text}</p>
      </div>
      <Link
        href="/contact"
        className="inline-flex h-10 shrink-0 items-center justify-center rounded-full bg-brand-gradient px-5 text-sm font-semibold text-white"
      >
        Contact us
      </Link>
    </div>
  );
}
