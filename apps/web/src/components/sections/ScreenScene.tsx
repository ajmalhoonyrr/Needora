import PhoneShot from "@/components/ui/PhoneShot";
import FloatCard, { type FloatCardIcon } from "@/components/ui/FloatCard";

// Visual for inner pages: one or two app screens rising out of a soft
// brand panel, with one floating card on top.

type Shot = { src: string; alt: string };

type Props = {
  phones: Shot[]; // first one is in front
  card: { icon: FloatCardIcon; tone?: string; title: string; text: string };
  priority?: boolean;
};

const phoneShadow = "shadow-[0_30px_60px_-20px_rgba(10,31,64,0.45)]";

export default function ScreenScene({ phones, card, priority }: Props) {
  const [front, back] = phones;

  return (
    <div className="relative h-[340px] w-full overflow-hidden rounded-[28px] border border-line bg-[linear-gradient(160deg,#eaf2ff_0%,#f6f9fe_55%,#ffffff_100%)] sm:h-[420px] lg:h-[440px] 2xl:h-[480px]">
      <div className="absolute -top-1/4 left-1/2 aspect-square w-[90%] -translate-x-1/2 rounded-full bg-[radial-gradient(circle,rgba(0,109,252,0.18)_0%,transparent_65%)]" />

      {back && (
        <PhoneShot
          src={back.src}
          alt={back.alt}
          className={`top-[15%] left-1/2 h-[104%] -translate-x-[92%] -rotate-[7deg] ${phoneShadow}`}
        />
      )}
      {front && (
        <PhoneShot
          src={front.src}
          alt={front.alt}
          priority={priority}
          className={`top-[8%] left-1/2 h-[112%] ${back ? "-translate-x-[12%]" : "-translate-x-1/2"} ${phoneShadow}`}
        />
      )}

      <FloatCard
        icon={card.icon}
        tone={card.tone ?? "bg-brand-gradient"}
        title={card.title}
        text={card.text}
        className="bottom-[7%] left-[5%] z-10 motion-safe:animate-float"
      />
    </div>
  );
}
