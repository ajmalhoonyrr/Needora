import Image from "next/image";
import Link from "next/link";
import SectionHeading from "@/components/ui/SectionHeading";

export type IconCard = {
  icon: string;
  title: string;
  text: string;
  href?: string;
};

type Props = {
  title?: string;
  subtitle?: string;
  items: IconCard[];
  canvas?: boolean;
  children?: React.ReactNode;
};

function Card({ item }: { item: IconCard }) {
  const body = (
    <>
      <div className="flex size-12 items-center justify-center rounded-[14px] bg-brand-soft">
        <Image src={item.icon} alt="" width={24} height={24} />
      </div>
      <h3 className="font-display text-lg font-semibold text-ink">{item.title}</h3>
      <p className="text-sm leading-[22px] text-muted">{item.text}</p>
    </>
  );
  const cls = "flex h-full flex-col gap-3.5 rounded-[20px] border border-line bg-white p-7 shadow-card";

  if (item.href) {
    return (
      <Link href={item.href} className={`${cls} transition hover:border-brand`}>
        {body}
      </Link>
    );
  }
  return <div className={cls}>{body}</div>;
}

export default function IconCards({ title, subtitle, items, canvas, children }: Props) {
  return (
    <section className={`py-[72px] ${canvas ? "bg-canvas" : ""}`}>
      <div className="wrap flex flex-col gap-10">
        {title && <SectionHeading title={title} subtitle={subtitle} />}
        <div className="grid gap-6 md:grid-cols-3">
          {items.map((item) => (
            <Card key={item.title} item={item} />
          ))}
        </div>
        {children}
      </div>
    </section>
  );
}
