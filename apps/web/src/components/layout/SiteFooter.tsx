import Image from "next/image";
import Link from "next/link";

const columns = [
  {
    title: "Company",
    links: [
      { label: "About", href: "/about" },
      { label: "For businesses", href: "/for-businesses" },
      { label: "Professionals", href: "/for-professionals" },
    ],
  },
  {
    title: "Support",
    links: [
      { label: "Help centre", href: "/help" },
      { label: "Trust & Safety", href: "/trust-and-safety" },
      { label: "Contact us", href: "/contact" },
      { label: "Get the app", href: "/download" },
    ],
  },
  {
    title: "Services",
    href: "/services",
    links: [
      { label: "Plumbing", href: "/services/plumbing" },
      { label: "Electrical", href: "/services/electrical" },
      { label: "AC repair", href: "/services/ac-repair" },
    ],
  },
  {
    title: "Legal",
    links: [
      { label: "Terms", href: "/legal/terms" },
      { label: "Privacy", href: "/legal/privacy" },
      { label: "Cookies", href: "/cookies" },
    ],
  },
];

export default function SiteFooter() {
  return (
    <footer className="border-t border-white/10 bg-ink pt-16 pb-10">
      <div className="wrap">
        <div className="flex flex-col gap-10 lg:flex-row lg:justify-between">
          <div className="lg:w-[320px]">
            <Link href="/" className="inline-flex items-center gap-2.5">
              <Image src="/images/logo-mark.png" alt="" width={36} height={36} className="rounded-[10px]" />
              <span className="font-display text-2xl font-bold text-white">Needora</span>
            </Link>
            <p className="mt-3 max-w-[300px] text-[15px] text-footer-text">Trusted help for the jobs at home.</p>
          </div>

          <div className="grid grid-cols-2 gap-x-8 gap-y-10 sm:grid-cols-4 lg:gap-x-4">
            {columns.map((col) => (
              <div key={col.title} className="flex flex-col lg:w-[160px] lg:gap-2">
                {col.href ? (
                  <Link href={col.href} className="mb-1 py-1 font-display text-[15px] font-semibold text-white hover:text-footer-text lg:py-0">
                    {col.title}
                  </Link>
                ) : (
                  <p className="mb-1 font-display text-[15px] font-semibold text-white">{col.title}</p>
                )}
                {col.links.map((link) => (
                  <Link key={link.href} href={link.href} className="py-2.5 text-sm text-footer-text transition-colors hover:text-white lg:py-0.5">
                    {link.label}
                  </Link>
                ))}
              </div>
            ))}
          </div>
        </div>

        <p className="mt-12 border-t border-white/10 pt-6 text-[13px] text-[#7890b2]">
          © 2026 Needora. COMSATS Sahiwal final year project, group BCS-102.
        </p>
      </div>
    </footer>
  );
}
