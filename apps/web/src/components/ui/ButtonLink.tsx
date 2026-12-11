import Image from "next/image";
import Link from "next/link";

type Variant = "primary" | "outline" | "white" | "ghost-white";

const styles: Record<Variant, string> = {
  primary: "bg-brand-gradient text-white shadow-card",
  outline: "border border-[#d5deef] bg-white text-ink hover:border-brand",
  white: "bg-white text-brand",
  "ghost-white": "border border-white text-white hover:bg-white/10",
};

type Props = {
  href: string;
  children: React.ReactNode;
  variant?: Variant;
  icon?: string;
};

export default function ButtonLink({ href, children, variant = "primary", icon }: Props) {
  return (
    <Link
      href={href}
      className={`inline-flex items-center justify-center gap-2 rounded-xl px-6 py-3.5 text-[15px] font-semibold transition hover:opacity-95 ${styles[variant]}`}
    >
      {icon && <Image src={icon} alt="" width={18} height={18} />}
      {children}
    </Link>
  );
}
