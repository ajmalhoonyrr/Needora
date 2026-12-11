import type { Metadata } from "next";
import ButtonLink from "@/components/ui/ButtonLink";
import PageHero from "@/components/sections/PageHero";
import IconCards from "@/components/sections/IconCards";
import CheckSplit from "@/components/sections/CheckSplit";
import CtaBanner from "@/components/sections/CtaBanner";
import ScreenScene from "@/components/sections/ScreenScene";

export const metadata: Metadata = {
  description: "Verification, ratings and review keep every job accountable.",
  alternates: { canonical: "/trust-and-safety" },
};

const safetyItems = [
  { icon: "/icons/shield.svg", title: "Verified professionals", text: "Documents are reviewed by our team." },
  { icon: "/icons/star.svg", title: "Ratings and trust score", text: "Quality is tracked after every job." },
  { icon: "/icons/home-blue.svg", title: "Safety rules", text: "Higher-risk jobs follow extra checks." },
  { icon: "/icons/chat.svg", title: "Dispute support", text: "Raise an issue and we review both sides." },
  { icon: "/icons/wallet.svg", title: "Clear payments", text: "Payment status is recorded for each job." },
  { icon: "/icons/user.svg", title: "Support team", text: "Get help if something goes wrong." },
];

export default function TrustAndSafetyPage() {
  return (
    <>
      <PageHero
        badge="Trust & Safety"
        title="Built on trust and safety"
        text="Verification, ratings and review keep every job accountable."
        visual={
          <ScreenScene
            phones={[{ src: "/images/app/figma-completion.png", alt: "Reviewing finished work in Needora with before and after photos" }]}
            card={{ icon: "check", tone: "bg-[#16a34a]", title: "Proof of work", text: "Before and after photos" }}
            priority
          />
        }
      >
        <ButtonLink href="/download" icon="/icons/home-white.svg">
          Get the app
        </ButtonLink>
      </PageHero>

      <IconCards title="How we keep jobs safe" items={safetyItems} />

      <CheckSplit
        title="How verification works"
        text="Every professional goes through document review before receiving requests."
        points={["Identity check", "Trade documents", "Second-reviewer approval"]}
        visual={
          <ScreenScene
            phones={[{ src: "/images/app/figma-pro-profile.png", alt: "A verified professional's profile in the Needora app" }]}
            card={{ icon: "shield", tone: "bg-[#16a34a]", title: "Reviewed by our team", text: "CNIC, skills and documents" }}
          />
        }
      />

      <CtaBanner
        title="Questions about safety?"
        text="Read our help centre or contact us."
        primary={{ label: "Help centre", href: "/help" }}
        secondary={{ label: "Contact us", href: "/contact" }}
      />

    </>
  );
}
