import SectionHeading from "@/components/ui/SectionHeading";
import FaqList, { type Faq } from "./FaqList";

export default function FaqSection({ title, items }: { title: string; items: Faq[] }) {
  return (
    <section className="bg-canvas py-[72px]">
      <div className="wrap flex flex-col gap-10">
        <SectionHeading title={title} />
        <FaqList items={items} />
      </div>
    </section>
  );
}
