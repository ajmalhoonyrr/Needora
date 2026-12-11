import ButtonLink from "@/components/ui/ButtonLink";

type Action = { label: string; href: string; icon?: string };

type Props = {
  title: string;
  text: string;
  primary: Action;
  secondary?: Action;
};

export default function CtaBanner({ title, text, primary, secondary }: Props) {
  return (
    <section className="bg-navy-gradient py-[72px]">
      <div className="wrap flex flex-col items-center gap-4 text-center">
        <h2 className="font-display text-balance text-[28px] leading-[36px] font-bold text-white md:text-[36px] md:leading-[44px]">{title}</h2>
        <p className="max-w-[640px] text-[17px] leading-[26px] text-[#bfd0ea]">{text}</p>
        <div className="flex flex-wrap justify-center gap-3">
          <ButtonLink href={primary.href} variant="white" icon={primary.icon}>
            {primary.label}
          </ButtonLink>
          {secondary && (
            <ButtonLink href={secondary.href} variant="ghost-white">
              {secondary.label}
            </ButtonLink>
          )}
        </div>
      </div>
    </section>
  );
}
