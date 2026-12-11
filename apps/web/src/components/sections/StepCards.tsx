import SectionHeading from "@/components/ui/SectionHeading";

type Step = { title: string; text: string };

type Props = {
  title: string;
  subtitle?: string;
  steps: Step[];
};

export default function StepCards({ title, subtitle, steps }: Props) {
  const cols = steps.length === 3 ? "md:grid-cols-3" : "sm:grid-cols-2 lg:grid-cols-4";

  return (
    <section className="py-[72px]">
      <div className="wrap flex flex-col gap-10">
        <SectionHeading title={title} subtitle={subtitle} />
        <div className={`grid gap-6 ${cols}`}>
          {steps.map((step, i) => (
            <div key={step.title} className="flex flex-col gap-3.5 rounded-[20px] bg-canvas p-7">
              <span className="flex size-11 items-center justify-center rounded-full bg-brand-gradient font-display text-lg font-bold text-white">
                {i + 1}
              </span>
              <h3 className="font-display text-lg font-semibold text-ink">{step.title}</h3>
              <p className="text-sm leading-[22px] text-muted">{step.text}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
