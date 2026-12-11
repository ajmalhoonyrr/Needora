"use client";

import { useEffect, useState } from "react";
import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";
import AdminIcon from "./AdminIcon";
import { adminNav } from "@/data/admin";

function isActive(pathname: string, href: string) {
  if (href === "/admin") return pathname === "/admin";
  return pathname === href || pathname.startsWith(href + "/");
}

function Brand() {
  return (
    <Link href="/admin" className="flex items-center gap-2.5 px-1.5">
      <Image src="/images/logo-mark.png" alt="" width={34} height={34} className="rounded-[9px]" />
      <span className="leading-tight">
        <span className="block font-display text-lg font-bold text-white">Needora</span>
        <span className="block text-[10.5px] font-medium tracking-[1.2px] text-white/60 uppercase">Admin console</span>
      </span>
    </Link>
  );
}

function NavLinks({ onNavigate }: { onNavigate?: () => void }) {
  const pathname = usePathname();
  return (
    <nav aria-label="Admin" className="mt-5 flex flex-col gap-1">
      {adminNav.map((item) => {
        const active = isActive(pathname, item.href);
        return (
          <Link
            key={item.href}
            href={item.href}
            onClick={onNavigate}
            aria-current={active ? "page" : undefined}
            className={`flex items-center gap-3 rounded-xl px-3 py-2.5 text-[13.5px] transition-colors ${
              active
                ? "bg-[linear-gradient(90deg,#006dfc,#0a8fe0)] font-semibold text-white shadow-[0_6px_14px_-6px_rgba(0,109,252,0.7)]"
                : "font-medium text-white/75 hover:bg-white/[0.07] hover:text-white"
            }`}
          >
            <AdminIcon name={item.icon} />
            {item.label}
          </Link>
        );
      })}
    </nav>
  );
}

export default function AdminSidebar() {
  const [open, setOpen] = useState(false);

  // Escape closes the drawer, and the page behind it should not scroll
  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && setOpen(false);
    document.addEventListener("keydown", onKey);
    document.body.style.overflow = "hidden";
    return () => {
      document.removeEventListener("keydown", onKey);
      document.body.style.overflow = "";
    };
  }, [open]);

  const panel = "flex flex-col bg-[linear-gradient(180deg,#0b1f3a,#011c3c)] px-4 py-6";

  return (
    <>
      {/* desktop: fixed column */}
      <aside className={`${panel} sticky top-0 hidden h-screen w-[248px] shrink-0 overflow-y-auto lg:flex`}>
        <Brand />
        <NavLinks />
      </aside>

      {/* mobile and tablet: top bar + drawer */}
      <div className="sticky top-0 z-40 flex h-16 items-center justify-between bg-[#0b1f3a] px-4 lg:hidden">
        <Brand />
        <button
          type="button"
          onClick={() => setOpen(true)}
          aria-label="Open menu"
          aria-expanded={open}
          aria-controls="admin-drawer"
          className="flex size-10 items-center justify-center rounded-xl text-white hover:bg-white/10"
        >
          <AdminIcon name="menu" className="size-6" />
        </button>
      </div>

      <div
        aria-hidden="true"
        onClick={() => setOpen(false)}
        className={`fixed inset-0 z-50 bg-ink/40 transition-opacity lg:hidden ${open ? "opacity-100" : "pointer-events-none opacity-0"}`}
      />
      <aside
        id="admin-drawer"
        inert={!open}
        className={`${panel} fixed inset-y-0 left-0 z-50 w-[272px] overflow-y-auto transition-transform duration-300 lg:hidden ${
          open ? "translate-x-0" : "-translate-x-full"
        }`}
      >
        <div className="flex items-center justify-between">
          <Brand />
          <button
            type="button"
            onClick={() => setOpen(false)}
            aria-label="Close menu"
            className="flex size-9 items-center justify-center rounded-xl text-white/80 hover:bg-white/10"
          >
            <AdminIcon name="close" className="size-5" />
          </button>
        </div>
        <NavLinks onNavigate={() => setOpen(false)} />
        {/* the avatar menu is only in the page header on desktop */}
        <Link
          href="/admin/login"
          className="mt-4 flex items-center gap-3 rounded-xl border-t border-white/10 px-3 pt-4 pb-2.5 text-[13.5px] font-medium text-white/75 hover:text-white"
        >
          <AdminIcon name="logout" />
          Sign out
        </Link>
      </aside>
    </>
  );
}
