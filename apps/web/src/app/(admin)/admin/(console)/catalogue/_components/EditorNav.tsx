"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";

// Sub-navigation shared by the editors of one category (A-25 to A-29).
export default function EditorNav({ slug }: { slug: string }) {
  const pathname = usePathname();
  const base = `/admin/catalogue/${slug}`;
  const links = [
    { label: "Details", href: base },
    { label: "Services & pricing", href: `${base}/services` },
    { label: "Skills", href: `${base}/skills` },
    { label: "Safety", href: `${base}/safety` },
    { label: "Questions", href: `${base}/questions` },
  ];

  return (
    <nav aria-label="Category editor" className="mb-4 flex gap-1 overflow-x-auto rounded-xl bg-[#eaf0f8] p-1">
      {links.map((link) => {
        const active = pathname === link.href;
        return (
          <Link
            key={link.href}
            href={link.href}
            aria-current={active ? "page" : undefined}
            className={`rounded-lg px-4 py-2 text-[13px] font-semibold whitespace-nowrap transition ${
              active ? "bg-white text-ink shadow-[0_2px_6px_rgba(11,31,58,0.1)]" : "text-muted hover:text-ink"
            }`}
          >
            {link.label}
          </Link>
        );
      })}
    </nav>
  );
}
