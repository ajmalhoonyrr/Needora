import type { Metadata } from "next";
import ButtonLink from "@/components/ui/ButtonLink";
import PageHero from "@/components/sections/PageHero";
import StepCards from "@/components/sections/StepCards";
import CheckSplit from "@/components/sections/CheckSplit";
import IconCards from "@/components/sections/IconCards";
import FaqSection from "@/components/sections/FaqSection";
import CtaBanner from "@/components/sections/CtaBanner";
import ScreenScene from "@/components/sections/ScreenScene";

export const metadata: Metadata = {
  description: "A simple flow that keeps customers and professionals informed at every step.",
  alternates: { canonical: "/how-it-works" },
};

export default function HowItWorksPage() {
  return (
    <>
      <PageHero
        title="How Needora works"
        text="A simple flow that keeps customers and professionals informed at every step."
        visual={
          <ScreenScene
            phones={[{ src: "/images/app/figma-report-problem.png", alt: "Reporting a problem in the Needora app by typing, voice or photos" }]}
            card={{ icon: "spark", title: "Describe it your way", text: "Type, speak or add photos" }}
            priority
          />
        }
      >
        <ButtonLink href="/download" icon="/icons/home-white.svg">
          Get the app
        </ButtonLink>
      </PageHero>

      <StepCards
        title="Four simple steps"
        steps={[
          { title: "Describe", text: "Tell us what is wrong." },
          { title: "Match", text: "Suitable professionals are suggested." },
          { title: "Do the job", text: "Track progress and chat." },
          { title: "Pay and rate", text: "Close the job and share feedback." },
        ]}
      />

      <CheckSplit
        title="AI that helps you describe the problem"
        text="Our assistant reads your note and photos to suggest the right category and questions."
        points={["Suggests a category", "Asks follow-up questions", "Flags safety concerns for review"]}
        visual={
          <ScreenScene
            phones={[{ src: "/images/app/figma-ai-assessment.png", alt: "AI assessment in the Needora app showing category, likely issue and severity" }]}
            card={{ icon: "spark", title: "AI assessment", text: "Category and likely issue" }}
          />
        }
      />

      <IconCards
        title="What happens next"
        items={[
          { icon: "/icons/clock.svg", title: "Quotes", text: "See the price details before work." },
          { icon: "/icons/pin.svg", title: "Tracking", text: "Know when your professional is on the way." },
          { icon: "/icons/wallet.svg", title: "Payment", text: "Pay once the job is done." },
        ]}
      />

      <FaqSection
        title="Good to know"
        items={[
          { question: "What if no one is available?", answer: "We widen the search and tell you if no match is found." },
          { question: "Can I cancel a request?", answer: "Yes, before the job starts. Rules are shown in the app." },
        ]}
      />

      <CtaBanner
        title="Try it today"
        text="Send your first request in minutes."
        primary={{ label: "Download the app", href: "/download", icon: "/icons/home-cta.svg" }}
      />

    </>
  );
}
