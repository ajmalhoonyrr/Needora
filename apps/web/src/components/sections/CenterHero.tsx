type Props = {
  badge?: string;
  title: string;
  text: string;
  children?: React.ReactNode;
};

export default function CenterHero({ badge, title, text, children }: Props) {
  return (
    <section className="bg-canvas pt-16 pb-12 md:pt-[72px]">
      <div className="wrap flex flex-col items-center gap-4 text-center">
        {badge && (
          <span className="rounded-full bg-brand-soft px-3 py-1.5 text-xs font-semibold text-brand-ink">{badge}</span>
        )}
        <h1 className="font-display text-balance text-[34px] leading-[42px] font-bold text-ink sm:text-[42px] sm:leading-[52px] xl:text-[52px] xl:leading-[64px]">
          {title}
        </h1>
        <p className="max-w-[640px] text-[17px] leading-[26px] text-muted">{text}</p>
        {children && <div className="mt-2 flex flex-wrap justify-center gap-3">{children}</div>}
      </div>
    </section>
  );
}
