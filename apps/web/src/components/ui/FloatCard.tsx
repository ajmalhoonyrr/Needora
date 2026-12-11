// small white card that floats over the app screenshots

const icons = {
  check: <path d="M20 6 9 17l-5-5" />,
  clock: (
    <>
      <circle cx="12" cy="12" r="9" />
      <path d="M12 7v5l3 2" />
    </>
  ),
  star: <path d="m12 3 2.8 5.7 6.2.9-4.5 4.4 1 6.2L12 17.3l-5.5 2.9 1-6.2L3 9.6l6.2-.9z" />,
  shield: (
    <>
      <path d="M12 3 5 6v5c0 4.5 3 8.3 7 10 4-1.7 7-5.5 7-10V6z" />
      <path d="m9 12 2 2 4-4" />
    </>
  ),
  spark: <path d="M12 3v4M12 17v4M3 12h4M17 12h4M6.3 6.3l2.5 2.5M15.2 15.2l2.5 2.5M6.3 17.7l2.5-2.5M15.2 8.8l2.5-2.5" />,
  wallet: (
    <>
      <rect x="3" y="6" width="18" height="13" rx="2" />
      <path d="M16 12.5h2M3 10h18" />
    </>
  ),
};

export type FloatCardIcon = keyof typeof icons;

type Props = {
  icon: FloatCardIcon;
  tone: string;
  title: string;
  text: string;
  className: string;
};

export default function FloatCard({ icon, tone, title, text, className }: Props) {
  return (
    <div
      className={`absolute flex items-center gap-2 rounded-2xl border border-white/70 bg-white/90 py-2 pr-3 pl-2 shadow-[0_14px_34px_-12px_rgba(10,31,64,0.28)] backdrop-blur-md sm:gap-3 sm:py-2.5 sm:pr-4 sm:pl-2.5 ${className}`}
    >
      <span className={`grid size-8 shrink-0 place-items-center rounded-xl text-white sm:size-9 ${tone}`}>
        <svg
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2.4"
          strokeLinecap="round"
          strokeLinejoin="round"
          className="size-4 sm:size-[18px]"
          aria-hidden="true"
        >
          {icons[icon]}
        </svg>
      </span>
      <div className="leading-tight">
        <p className="text-xs font-semibold text-ink sm:text-[13px]">{title}</p>
        <p className="mt-0.5 hidden text-xs text-muted sm:block">{text}</p>
      </div>
    </div>
  );
}
