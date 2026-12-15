import Link from "next/link";
import AdminIcon, { type IconName } from "./AdminIcon";
import UserMenu from "./UserMenu";
import { tones, type Tone } from "@/data/admin";

// Small building blocks shared by every admin screen. Kept server-safe (no hooks)
// so both server pages and client pages can use them.

type Variant = "primary" | "ghost" | "danger";

export function buttonClass(variant: Variant = "ghost", small = false) {
  const size = small ? "px-3.5 py-2 text-[12.5px]" : "px-[18px] py-[11px] text-[13px]";
  const look = {
    primary: "bg-[linear-gradient(90deg,#0062f0,#0a8fe0)] text-white shadow-[0_6px_14px_-6px_rgba(0,109,252,0.6)] hover:brightness-105",
    ghost: "border-[1.5px] border-[#d5deef] bg-white text-ink hover:border-brand/40 hover:text-brand-ink",
    danger: "bg-[linear-gradient(90deg,#c22b2b,#e04848)] text-white shadow-[0_6px_14px_-6px_rgba(220,59,59,0.6)] hover:brightness-105",
  }[variant];
  return `inline-flex items-center justify-center gap-2 rounded-xl font-display font-semibold whitespace-nowrap transition disabled:opacity-50 ${size} ${look}`;
}

export function ButtonLink({
  href,
  variant = "ghost",
  icon,
  small,
  children,
}: {
  href: string;
  variant?: Variant;
  icon?: IconName;
  small?: boolean;
  children: React.ReactNode;
}) {
  return (
    <Link href={href} className={buttonClass(variant, small)}>
      {icon && <AdminIcon name={icon} className="size-4" />}
      {children}
    </Link>
  );
}

export function PageHeader({
  title,
  text,
  back,
  actions,
}: {
  title: string;
  text?: string;
  back?: { href: string; label: string };
  actions?: React.ReactNode;
}) {
  return (
    <header className="mb-5 flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
      <div className="min-w-0">
        {back && (
          <Link href={back.href} className="mb-1.5 inline-flex items-center gap-1.5 text-[13px] font-medium text-muted hover:text-brand-ink">
            <AdminIcon name="arrow" className="size-3.5 rotate-180" />
            {back.label}
          </Link>
        )}
        <h1 className="font-display text-[22px] leading-tight font-bold text-ink sm:text-[26px]">{title}</h1>
        {text && <p className="mt-1 text-[13.5px] text-muted">{text}</p>}
      </div>
      <div className="flex flex-wrap items-center gap-2.5">
        {actions}
        <span className="hidden lg:block">
          <UserMenu />
        </span>
      </div>
    </header>
  );
}

export function Card({
  title,
  action,
  className = "",
  children,
}: {
  title?: string;
  action?: React.ReactNode;
  className?: string;
  children: React.ReactNode;
}) {
  return (
    <section className={`rounded-[18px] border border-line bg-white p-[18px] shadow-[0_2px_5px_rgba(11,31,58,0.05)] ${className}`}>
      {(title || action) && (
        <div className="mb-3.5 flex items-center justify-between gap-3">
          {title && <h2 className="font-display text-[15px] font-semibold text-ink">{title}</h2>}
          {action}
        </div>
      )}
      {children}
    </section>
  );
}

export function CardLink({ href, children }: { href: string; children: React.ReactNode }) {
  return (
    <Link href={href} className="text-[12.5px] font-semibold text-brand-ink hover:underline">
      {children}
    </Link>
  );
}

export function Pill({ tone = "blue", children }: { tone?: Tone; children: React.ReactNode }) {
  return <span className={`inline-flex rounded-full px-2.5 py-1 text-[11.5px] font-semibold whitespace-nowrap ${tones[tone].pill}`}>{children}</span>;
}

export function StatCard({
  label,
  value,
  note,
  tone = "blue",
  icon,
  href,
}: {
  label: string;
  value: string;
  note?: string;
  tone?: Tone;
  icon: IconName;
  href?: string;
}) {
  const body = (
    <>
      <div className="flex items-center justify-between gap-2">
        <p className="text-[12px] font-medium text-muted">{label}</p>
        <span className={`flex size-[30px] items-center justify-center rounded-[10px] ${tones[tone].icon}`}>
          <AdminIcon name={icon} className="size-4" />
        </span>
      </div>
      <p className="mt-1.5 font-display text-2xl font-bold text-ink sm:text-[26px]">{value}</p>
      {note && <p className={`mt-1 text-[11.5px] font-medium ${tones[tone].text}`}>{note}</p>}
    </>
  );
  const cls = "block rounded-[18px] border border-line bg-white px-[18px] py-4 shadow-[0_2px_5px_rgba(11,31,58,0.05)]";
  return href ? (
    <Link href={href} className={`${cls} transition hover:-translate-y-0.5 hover:border-brand/30`}>
      {body}
    </Link>
  ) : (
    <div className={cls}>{body}</div>
  );
}

export function StatGrid({ children }: { children: React.ReactNode }) {
  return <div className="mb-4 grid grid-cols-2 gap-3 sm:gap-3.5 xl:grid-cols-4">{children}</div>;
}

export type Column<T> = { label: string; cell: (row: T) => React.ReactNode; className?: string };

// Plain table that scrolls sideways on small screens instead of squeezing.
export function DataTable<T>({
  columns,
  rows,
  rowKey,
  emptyTitle = "No results",
  empty = "Nothing to show yet.",
  emptyAction,
}: {
  columns: Column<T>[];
  rows: T[];
  rowKey: (row: T) => string;
  emptyTitle?: string;
  empty?: string;
  emptyAction?: React.ReactNode;
}) {
  if (rows.length === 0) return <EmptyState title={emptyTitle} text={empty} action={emptyAction} />;
  return (
    <div className="-mx-[18px] overflow-x-auto px-[18px]">
      <table className="w-full min-w-[640px] border-separate border-spacing-0 text-left text-[13px]">
        <thead>
          <tr>
            {columns.map((col, i) => (
              <th
                key={col.label}
                scope="col"
                className={`bg-canvas px-3 py-2.5 text-[10.5px] font-semibold tracking-[0.6px] text-muted uppercase ${
                  i === 0 ? "rounded-l-[10px]" : ""
                } ${i === columns.length - 1 ? "rounded-r-[10px]" : ""} ${col.className ?? ""}`}
              >
                {col.label}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((row) => (
            <tr key={rowKey(row)} className="group">
              {columns.map((col) => (
                <td key={col.label} className={`border-b border-[#eef2f8] px-3 py-3.5 text-[#3a4a63] group-last:border-0 ${col.className ?? ""}`}>
                  {col.cell(row)}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

// first column of a table that opens a detail page
export function RowLink({ href, children }: { href: string; children: React.ReactNode }) {
  return (
    <Link href={href} className="font-semibold text-ink hover:text-brand-ink hover:underline">
      {children}
    </Link>
  );
}

export function KeyValues({ items }: { items: { label: string; value: React.ReactNode }[] }) {
  return (
    <dl className="divide-y divide-[#eef2f8]">
      {items.map((item) => (
        <div key={item.label} className="flex items-center justify-between gap-4 py-3 text-[13.5px]">
          <dt className="text-muted">{item.label}</dt>
          <dd className="text-right font-semibold text-ink">{item.value}</dd>
        </div>
      ))}
    </dl>
  );
}

export function ActivityList({
  items,
}: {
  items: { title: string; text?: string; meta?: string; href?: string; tone?: Tone }[];
}) {
  return (
    <ul className="flex flex-col gap-1">
      {items.map((item) => {
        const row = (
          <>
            <span className={`mt-1.5 size-2 shrink-0 rounded-full ${tones[item.tone ?? "blue"].bar}`} />
            <span className="min-w-0 flex-1">
              <span className="block text-[13.5px] font-medium text-ink">{item.title}</span>
              {item.text && <span className="block text-[12.5px] text-muted">{item.text}</span>}
            </span>
            {item.meta && <span className="shrink-0 text-[12px] text-muted">{item.meta}</span>}
          </>
        );
        return (
          <li key={item.title}>
            {item.href ? (
              <Link href={item.href} className="-mx-2 flex items-start gap-3 rounded-xl px-2 py-2 hover:bg-canvas">
                {row}
              </Link>
            ) : (
              <div className="flex items-start gap-3 py-2">{row}</div>
            )}
          </li>
        );
      })}
    </ul>
  );
}

export function ProgressRow({ label, value, percent, tone = "blue" }: { label: string; value?: string; percent: number; tone?: Tone }) {
  return (
    <div>
      <div className="mb-1.5 flex justify-between text-[12.5px]">
        <span className="font-medium text-ink">{label}</span>
        <span className={`font-display font-semibold ${tones[tone].text}`}>{value ?? `${percent}%`}</span>
      </div>
      <div className="h-2 rounded-full bg-[#eef2f8]">
        <div className={`h-2 rounded-full ${tones[tone].bar}`} style={{ width: `${Math.min(percent, 100)}%` }} />
      </div>
    </div>
  );
}

export function InfoNote({ tone = "blue", children }: { tone?: Tone; children: React.ReactNode }) {
  return (
    <p className={`flex items-start gap-2.5 rounded-xl px-3.5 py-3 text-[13px] leading-5 ${tones[tone].pill}`}>
      <AdminIcon name={tone === "blue" ? "spark" : "alert"} className="mt-px size-4" />
      <span>{children}</span>
    </p>
  );
}

// shown on modules that are planned but not built yet, instead of sample data
export function ComingSoon({ title, text }: { title: string; text: string }) {
  return (
    <Card>
      <div className="flex flex-col items-center px-4 py-14 text-center">
        <span className="flex size-14 items-center justify-center rounded-2xl bg-brand-soft text-brand">
          <AdminIcon name="spark" className="size-6" />
        </span>
        <span className="mt-4 rounded-full bg-brand-soft px-3 py-1 text-[12px] font-semibold text-brand">Coming soon</span>
        <p className="mt-3 font-display text-base font-semibold text-ink">{title}</p>
        <p className="mt-1 max-w-md text-[13.5px] text-muted">{text}</p>
      </div>
    </Card>
  );
}

export function EmptyState({ title, text, action }: { title: string; text: string; action?: React.ReactNode }) {
  return (
    <div className="flex flex-col items-center px-4 py-12 text-center">
      <span className="flex size-14 items-center justify-center rounded-2xl bg-brand-soft text-brand">
        <AdminIcon name="file" className="size-6" />
      </span>
      <p className="mt-4 font-display text-base font-semibold text-ink">{title}</p>
      <p className="mt-1 max-w-sm text-[13.5px] text-muted">{text}</p>
      {action && <div className="mt-5">{action}</div>}
    </div>
  );
}

// responsive two-column split used by most detail screens
export function Split({ children, side }: { children: React.ReactNode; side: React.ReactNode }) {
  return (
    <div className="grid items-start gap-4 xl:grid-cols-[minmax(0,1fr)_380px]">
      <div className="flex min-w-0 flex-col gap-4">{children}</div>
      <div className="flex min-w-0 flex-col gap-4">{side}</div>
    </div>
  );
}
