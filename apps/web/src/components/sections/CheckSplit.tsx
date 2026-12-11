import Image from "next/image";

type Props = {
  title: string;
  text: string;
  points: string[];
  image?: string;
  imageAlt?: string;
  visual?: React.ReactNode; // used instead of the photo
};

export default function CheckSplit({ title, text, points, image, imageAlt = "", visual }: Props) {
  return (
    <section className="py-14 md:py-[72px]">
      <div className="wrap flex flex-col gap-10 lg:flex-row lg:items-center lg:gap-16 xl:gap-20">
        <div className="flex flex-1 flex-col gap-[18px]">
          <h2 className="font-display text-balance text-[28px] leading-[36px] font-bold text-ink md:text-[32px] md:leading-10">{title}</h2>
          <p className="max-w-[520px] text-base leading-[26px] text-muted md:text-[17px]">{text}</p>
          <ul className="flex flex-col gap-[18px]">
            {points.map((point) => (
              <li key={point} className="flex items-center gap-2.5 text-[15px] text-ink">
                <Image src="/icons/check.svg" alt="" width={20} height={20} />
                {point}
              </li>
            ))}
          </ul>
        </div>
        {visual ? (
          <div className="w-full shrink-0 lg:w-[48%]">{visual}</div>
        ) : (
          image && (
            <div className="relative h-[240px] w-full shrink-0 overflow-hidden rounded-3xl bg-[#dce6f7] sm:h-[340px] lg:h-[360px] lg:w-[48%] 2xl:h-[400px]">
              <Image src={image} alt={imageAlt} fill sizes="(max-width: 1024px) 100vw, 48vw" className="object-cover" />
            </div>
          )
        )}
      </div>
    </section>
  );
}
