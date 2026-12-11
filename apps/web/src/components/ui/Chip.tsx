import Link from "next/link";

export default function Chip({ href, active, children }: { href: string; active?: boolean; children: React.ReactNode }) {
  return (
    <Link
      href={href}
      className={`inline-flex h-9 items-center rounded-full px-4 text-xs font-semibold transition-colors sm:h-8 sm:px-3.5 ${
        active ? "bg-brand text-white" : "bg-brand-soft text-brand-ink hover:bg-[#dbe9ff]"
      }`}
    >
      {children}
    </Link>
  );
}
