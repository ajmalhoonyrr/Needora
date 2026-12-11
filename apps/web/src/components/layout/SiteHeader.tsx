"use client";

import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useState, useSyncExternalStore } from "react";

// support pages (help, trust & safety) live in the footer
const navLinks = [
  { label: "Home", href: "/" },
  { label: "Services", href: "/services" },
  { label: "How it works", href: "/how-it-works" },
  { label: "Professionals", href: "/for-professionals" },
];

function isActive(pathname: string, href: string) {
  if (href === "/") return pathname === "/";
  return pathname.startsWith(href);
}

// true once the page is scrolled a little, used to show the header shadow
function subscribeScroll(callback: () => void) {
  window.addEventListener("scroll", callback, { passive: true });
  return () => window.removeEventListener("scroll", callback);
}
const getScrolled = () => window.scrollY > 8;
const getScrolledOnServer = () => false;

function ArrowIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="M5 12h14M13 6l6 6-6 6" />
    </svg>
  );
}

export default function SiteHeader() {
  const pathname = usePathname();
  const [menuOpen, setMenuOpen] = useState(false);
  const scrolled = useSyncExternalStore(subscribeScroll, getScrolled, getScrolledOnServer);

  // while the mobile menu is open: stop the page scrolling and let Escape close it
  useEffect(() => {
    if (!menuOpen) return;

    const closeOnEscape = (e: KeyboardEvent) => {
      if (e.key === "Escape") setMenuOpen(false);
    };
    const closeOnDesktop = () => {
      if (window.innerWidth >= 1024) setMenuOpen(false);
    };

    document.body.style.overflow = "hidden";
    window.addEventListener("keydown", closeOnEscape);
    window.addEventListener("resize", closeOnDesktop);
    return () => {
      document.body.style.overflow = "";
      window.removeEventListener("keydown", closeOnEscape);
      window.removeEventListener("resize", closeOnDesktop);
    };
  }, [menuOpen]);

  const solid = scrolled || menuOpen;

  return (
    <>
      <header
        className={`sticky top-0 z-50 border-b backdrop-blur-xl backdrop-saturate-150 transition-[background-color,border-color,box-shadow] duration-300 ${
          solid
            ? "border-line/80 bg-white/80 shadow-[0_8px_30px_-12px_rgba(10,31,64,0.18)]"
            : "border-transparent bg-white/60"
        }`}
      >
        <div className="wrap flex h-[68px] items-center justify-between gap-4 lg:h-20">
          <Link href="/" aria-label="Needora home" className="flex shrink-0 items-center gap-2.5" onClick={() => setMenuOpen(false)}>
            <Image src="/images/logo-mark.png" alt="" width={40} height={40} className="size-9 rounded-[10px] lg:size-10" priority />
            <span className="font-display text-[22px] font-bold tracking-tight text-ink lg:text-2xl">Needora</span>
          </Link>

          <nav
            aria-label="Main"
            className="hidden items-center gap-0.5 rounded-full border border-line/80 bg-canvas/90 p-1 text-[14px] font-medium lg:flex xl:text-[15px] 2xl:text-base"
          >
            {navLinks.map((link) => {
              const active = isActive(pathname, link.href);
              return (
                <Link
                  key={link.href}
                  href={link.href}
                  aria-current={active ? "page" : undefined}
                  className={`rounded-full px-3 py-2 transition-all xl:px-4 ${
                    active
                      ? "bg-white font-semibold text-brand shadow-[0_2px_8px_-2px_rgba(10,31,64,0.15)] ring-1 ring-line/70"
                      : "text-ink/75 hover:bg-white/70 hover:text-ink"
                  }`}
                >
                  {link.label}
                </Link>
              );
            })}
          </nav>

          <Link
            href="/download"
            className="group hidden shrink-0 items-center gap-2 rounded-xl bg-brand-gradient px-5 py-3.5 text-[15px] font-semibold text-white shadow-[0_8px_20px_-8px_rgba(0,109,252,0.6)] transition-all duration-200 hover:-translate-y-0.5 hover:shadow-[0_12px_24px_-8px_rgba(0,109,252,0.7)] lg:flex"
          >
            Get the app
            <span className="transition-transform duration-200 group-hover:translate-x-0.5">
              <ArrowIcon />
            </span>
          </Link>

          {/* hamburger, the three bars turn into an X */}
          <button
            type="button"
            className="relative flex size-11 items-center justify-center rounded-xl border border-line/80 bg-white/70 text-ink lg:hidden"
            aria-label={menuOpen ? "Close menu" : "Open menu"}
            aria-expanded={menuOpen}
            aria-controls="mobile-menu"
            onClick={() => setMenuOpen(!menuOpen)}
          >
            <span className={`absolute h-0.5 w-5 rounded-full bg-current transition-transform duration-300 ${menuOpen ? "rotate-45" : "-translate-y-1.5"}`} />
            <span className={`absolute h-0.5 w-5 rounded-full bg-current transition-opacity duration-200 ${menuOpen ? "opacity-0" : ""}`} />
            <span className={`absolute h-0.5 w-5 rounded-full bg-current transition-transform duration-300 ${menuOpen ? "-rotate-45" : "translate-y-1.5"}`} />
          </button>
        </div>

        <div
          id="mobile-menu"
          className={`absolute inset-x-0 top-full border-b border-line/80 bg-white/95 backdrop-blur-xl transition-[opacity,transform,visibility] duration-300 lg:hidden ${
            menuOpen ? "visible translate-y-0 opacity-100" : "invisible -translate-y-2 opacity-0"
          }`}
        >
          <nav aria-label="Mobile" className="wrap max-h-[calc(100dvh-68px)] overflow-y-auto pt-3 pb-6">
            {navLinks.map((link) => {
              const active = isActive(pathname, link.href);
              return (
                <Link
                  key={link.href}
                  href={link.href}
                  onClick={() => setMenuOpen(false)}
                  aria-current={active ? "page" : undefined}
                  className={`flex items-center justify-between rounded-xl px-4 py-3.5 text-base font-medium transition-colors ${
                    active ? "bg-brand-soft text-brand-ink" : "text-ink hover:bg-canvas"
                  }`}
                >
                  {link.label}
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true" className={active ? "" : "text-[#9aa8bf]"}>
                    <path d="M9 6l6 6-6 6" />
                  </svg>
                </Link>
              );
            })}
            <Link
              href="/download"
              onClick={() => setMenuOpen(false)}
              className="mt-4 flex items-center justify-center gap-2 rounded-xl bg-brand-gradient px-6 py-3.5 text-[15px] font-semibold text-white shadow-[0_8px_20px_-8px_rgba(0,109,252,0.6)]"
            >
              Get the app
              <ArrowIcon />
            </Link>
          </nav>
        </div>
      </header>

      {/* dims the page behind the mobile menu, tap to close */}
      <div
        aria-hidden="true"
        onClick={() => setMenuOpen(false)}
        className={`fixed inset-0 z-40 bg-ink/25 backdrop-blur-[2px] transition-opacity duration-300 lg:hidden ${
          menuOpen ? "opacity-100" : "pointer-events-none opacity-0"
        }`}
      />
    </>
  );
}
