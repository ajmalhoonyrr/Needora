type Props = {
  title: string;
  subtitle?: string;
};

export default function SectionHeading({ title, subtitle }: Props) {
  return (
    <div className="mx-auto flex max-w-[760px] flex-col items-center gap-3 text-center">
      <h2 className="font-display text-balance text-[28px] leading-[36px] font-bold text-ink md:text-[36px] md:leading-[44px]">{title}</h2>
      {subtitle && <p className="max-w-[680px] text-[17px] leading-[26px] text-muted">{subtitle}</p>}
    </div>
  );
}
