import Image from "next/image";

type Props = {
  badge?: string;
  title: string;
  text: string;
  image?: string;
  imageAlt?: string;
  visual?: React.ReactNode; // used instead of the photo (home page)
  children?: React.ReactNode; // buttons
  fullScreen?: boolean; // home page: fill the first screen on desktop
};

export default function PageHero({ badge, title, text, image, imageAlt = "", visual, children, fullScreen }: Props) {
  // full screen = viewport height minus the header (80px + 1px border), but never taller than 1000px on huge monitors
  const sectionSize = fullScreen
    ? "py-10 md:py-16 lg:flex lg:min-h-[min(calc(100svh_-_81px),1000px)] lg:items-center lg:py-12"
    : "py-10 md:py-16 xl:py-20";
  const imageSize = fullScreen
    ? "h-[240px] sm:h-[340px] lg:h-[clamp(340px,50svh,460px)]"
    : "h-[240px] sm:h-[340px] lg:h-[380px] 2xl:h-[420px]";

  return (
    <section className={`bg-canvas ${sectionSize}`}>
      <div className="wrap flex flex-col gap-10 lg:flex-row lg:items-center lg:gap-14 xl:gap-20">
        <div className="flex flex-1 flex-col items-start gap-5">
          {badge && (
            <span className="rounded-full bg-brand-soft px-3 py-1.5 text-xs font-semibold text-brand-ink">{badge}</span>
          )}
          <h1 className="font-display text-balance text-[32px] leading-[40px] font-bold tracking-tight text-ink sm:text-[40px] sm:leading-[50px] xl:text-[46px] xl:leading-[56px] 2xl:text-[50px] 2xl:leading-[60px]">
            {title}
          </h1>
          <p className="max-w-[520px] text-base leading-7 text-muted md:text-[17px]">{text}</p>
          {children && <div className="mt-1 flex flex-wrap gap-3">{children}</div>}
        </div>

        {/* photo: full width when stacked, fixed share of the row on desktop */}
        {visual ? (
          <div className="w-full shrink-0 lg:w-[46%]">{visual}</div>
        ) : (
          image && (
            <div className={`relative w-full shrink-0 overflow-hidden rounded-[28px] bg-[#dce6f7] lg:w-[42%] ${imageSize}`}>
              <Image
                src={image}
                alt={imageAlt}
                fill
                priority
                sizes="(max-width: 1024px) 100vw, 42vw"
                className="object-cover"
              />
            </div>
          )
        )}
      </div>
    </section>
  );
}
