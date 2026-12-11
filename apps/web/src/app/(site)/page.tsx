import type { Metadata } from "next";
import ButtonLink from "@/components/ui/ButtonLink";
import PageHero from "@/components/sections/PageHero";
import AppShowcase from "@/components/sections/AppShowcase";
import IconCards from "@/components/sections/IconCards";
import StepCards from "@/components/sections/StepCards";
import CheckSplit from "@/components/sections/CheckSplit";
import FaqSection from "@/components/sections/FaqSection";
import CtaBanner from "@/components/sections/CtaBanner";
import ScreenScene from "@/components/sections/ScreenScene";

// title and description come from the root layout
export const metadata: Metadata = {
  alternates: { canonical: "/" },
};

const highlights = [
  { value: "4 steps", label: "Request to done" },
  { value: "Verified", label: "Professionals" },
  { value: "In-app", label: "Chat and tracking" },
  { value: "Rated", label: "Every finished job" },
];

const popularServices = [
  { icon: "/icons/wrench.svg", title: "Plumbing", text: "Leaks, drains, taps and geysers.", href: "/services/plumbing" },
  { icon: "/icons/home-blue.svg", title: "Electrical", text: "Wiring, switches, fans and fittings.", href: "/services/electrical" },
  { icon: "/icons/home-blue.svg", title: "AC repair", text: "Servicing and fault finding.", href: "/services/ac-repair" },
];

const steps = [
  { title: "Describe the problem", text: "Add a short note and photos." },
  { title: "Get matched", text: "We find suitable professionals." },
  { title: "Track the job", text: "Chat and follow progress live." },
  { title: "Pay and rate", text: "Pay after the work and leave a rating." },
];

const faqs = [
  { question: "How do I request a service?", answer: "Open the app, describe the problem and send your request." },
  {
    question: "Are professionals verified?",
    answer: "Professionals submit documents that our team reviews before they go live.",
  },
  {
    question: "Can I chat with the professional?",
    answer: "Yes, chat is available inside the app once a job is accepted.",
  },
];

export default function HomePage() {
  return (
    <>
      <PageHero
        badge="AI-assisted matching"
        title="Reliable home services, one request away"
        text="Describe the problem, get matched with a verified professional, and follow the job from your phone."
        visual={<AppShowcase />}
        fullScreen
      >
        <ButtonLink href="/download" icon="/icons/home-white.svg">
          Get the app
        </ButtonLink>
        <ButtonLink href="/how-it-works" variant="outline">
          See how it works
        </ButtonLink>
      </PageHero>

      <section className="pt-8 md:pt-12">
        <div className="wrap grid grid-cols-2 gap-3 sm:gap-4 md:grid-cols-4 md:gap-6">
          {highlights.map((item) => (
            <div key={item.value} className="flex flex-col items-center gap-1 rounded-[18px] border border-line bg-canvas px-3 py-5 text-center md:px-6 md:py-6">
              <p className="font-display text-2xl font-bold text-brand md:text-[28px]">{item.value}</p>
              <p className="text-sm text-muted">{item.label}</p>
            </div>
          ))}
        </div>
      </section>

      <IconCards title="Popular services" subtitle="Everyday jobs, handled by checked professionals." items={popularServices} />

      <StepCards title="How Needora works" subtitle="From problem to finished job in four steps." steps={steps} />

      <CheckSplit
        title="Why customers trust Needora"
        text="Every professional is checked before joining and rated after each job."
        points={[
          "Verified professionals",
          "Clear details before work starts",
          "In-app chat and job tracking",
          "Ratings after every completed job",
        ]}
        visual={
          <ScreenScene
            phones={[{ src: "/images/app/figma-matched.png", alt: "Needora app listing matched professionals with their ratings" }]}
            card={{ icon: "shield", tone: "bg-[#16a34a]", title: "Verified professionals", text: "Documents checked by our team" }}
          />
        }
      />

      <FaqSection title="Questions people ask" items={faqs} />

      <CtaBanner
        title="Ready to get started?"
        text="Download the Needora app and send your first request."
        primary={{ label: "Download the app", href: "/download", icon: "/icons/home-cta.svg" }}
        secondary={{ label: "Join as a professional", href: "/for-professionals" }}
      />

    </>
  );
}
