"use client";

import { useEffect, useRef, useState } from "react";
import Link from "next/link";
import AdminIcon from "./AdminIcon";
import { staffUser } from "@/data/admin";

export default function UserMenu() {
  const [open, setOpen] = useState(false);
  const ref = useRef<HTMLDivElement>(null);

  // close when clicking outside or pressing Escape
  useEffect(() => {
    if (!open) return;
    const onClick = (e: MouseEvent) => !ref.current?.contains(e.target as Node) && setOpen(false);
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && setOpen(false);
    document.addEventListener("mousedown", onClick);
    document.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("mousedown", onClick);
      document.removeEventListener("keydown", onKey);
    };
  }, [open]);

  return (
    <div ref={ref} className="relative">
      <button
        type="button"
        onClick={() => setOpen(!open)}
        aria-label={`Account menu for ${staffUser.name}`}
        aria-expanded={open}
        className="flex size-10 items-center justify-center rounded-full bg-[linear-gradient(90deg,#0062f0,#0a8fe0)] font-display text-[13px] font-semibold text-white"
      >
        {staffUser.initials}
      </button>
      {open && (
        <div className="absolute top-12 right-0 z-30 w-60 rounded-2xl border border-line bg-white p-2 shadow-[0_16px_40px_rgba(11,31,58,0.14)]">
          <div className="px-3 py-2.5">
            <p className="text-sm font-semibold text-ink">{staffUser.name}</p>
            <p className="text-[12.5px] text-muted">{staffUser.role}</p>
          </div>
          <div className="my-1 h-px bg-line" />
          <Link href="/admin/settings" className="flex items-center gap-2.5 rounded-xl px-3 py-2.5 text-[13.5px] text-ink hover:bg-canvas">
            <AdminIcon name="settings" className="size-4 text-muted" />
            Settings
          </Link>
          <Link href="/admin/login" className="flex items-center gap-2.5 rounded-xl px-3 py-2.5 text-[13.5px] text-[#b42318] hover:bg-[#fdecec]">
            <AdminIcon name="logout" className="size-4" />
            Sign out
          </Link>
        </div>
      )}
    </div>
  );
}
