import type { Metadata } from "next";
import { notFound } from "next/navigation";
import ButtonLink from "@/components/ui/ButtonLink";
import PageHero from "@/components/sections/PageHero";
import IconCards from "@/components/sections/IconCards";
import StepCards from "@/components/sections/StepCards";
import FaqSection from "@/components/sections/FaqSection";
import CtaBanner from "@/components/sections/CtaBanner";
import { categories, getCategory, withArticle } from "@/data/categories";
import ScreenScene from "@/components/sections/ScreenScene";

// all slugs are built ahead of time, so waiting for params is fine here
export const instant = false;

export function generateStaticParams() {
  return categories.map((c) => ({ slug: c.slug }));
}

export async function generateMetadata(props: PageProps<"/services/[slug]">): Promise<Metadata> {
  const { slug } = await props.params;
  const category = getCategory(slug);
  if (!category) return {};
  return {
    description: category.heroText,
    alternates: { canonical: `/services/${slug}` },
  };
}

export default async function CategoryPage(props: PageProps<"/services/[slug]">) {
  const { slug } = await props.params;
  const category = getCategory(slug);
  if (!category) notFound();

  return (
    <>
      <PageHero
        badge={category.name}
        title={`${category.name} services in Sahiwal`}
        text={category.heroText}
        visual={
          <ScreenScene
            phones={[{ src: "/images/app/figma-catalogue.png", alt: "All services screen in the Needora app" }]}
            card={{ icon: "check", tone: "bg-[#16a34a]", title: category.name, text: "Verified pros in Sahiwal" }}
            priority
          />
        }
      >
        <ButtonLink href="/download" icon="/icons/home-white.svg">
          {`Request ${withArticle(category.pro)}`}
        </ButtonLink>
        <ButtonLink href="/services" variant="outline">
          See pricing details
        </ButtonLink>
      </PageHero>

      <IconCards
        title="What we cover"
        items={category.covers.map((item) => ({ icon: category.icon, title: item.title, text: item.text }))}
      />

      <StepCards
        title="How it works"
        steps={[
          { title: "Describe", text: "Tell us the problem." },
          { title: "Match", text: `Get a suitable ${category.pro}.` },
          { title: "Done", text: "Pay after the work." },
        ]}
      />

      <FaqSection
        title={`${category.name} questions`}
        items={[
          { question: "How fast can someone come?", answer: "Time depends on availability and is shown in the app." },
          { question: "Will I see the price first?", answer: "Yes, details are shown before work starts." },
        ]}
      />

      <CtaBanner
        title={`Need ${withArticle(category.pro)}?`}
        text="Send a request in the app."
        primary={{ label: "Download the app", href: "/download", icon: "/icons/home-cta.svg" }}
      />

    </>
  );
}
