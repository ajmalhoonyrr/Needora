import type { Metadata } from "next";
import ButtonLink from "@/components/ui/ButtonLink";
import PageHero from "@/components/sections/PageHero";
import StepCards from "@/components/sections/StepCards";
import IconCards from "@/components/sections/IconCards";
import CtaBanner from "@/components/sections/CtaBanner";
import ScreenScene from "@/components/sections/ScreenScene";

export const metadata: Metadata = {
  description: "Receive requests near you, build a trusted profile and get paid through the app.",
  alternates: { canonical: "/for-professionals" },
};

export default function ForProfessionalsPage() {
  return (
    <>
      <PageHero
        badge="For professionals"
        title="Grow your work with Needora"
        text="Receive requests near you, build a trusted profile and get paid through the app."
        visual={
          <ScreenScene
            phones={[
              { src: "/images/app/figma-pro-dashboard.png", alt: "Needora professional dashboard with today's earnings and new requests" },
              { src: "/images/app/figma-pro-requests.png", alt: "Job requests near the professional in the Needora app" },
            ]}
            card={{ icon: "wallet", tone: "bg-[#16a34a]", title: "Paid through the app", text: "Earnings tracked per job" }}
            priority
          />
        }
      >
        <ButtonLink href="/for-professionals/apply" icon="/icons/home-white.svg">
          Join as a professional
        </ButtonLink>
        <ButtonLink href="/trust-and-safety" variant="outline">
          How verification works
        </ButtonLink>
      </PageHero>

      <StepCards
        title="How to join"
        steps={[
          { title: "Apply", text: "Share your trade and area." },
          { title: "Verify", text: "Upload your documents." },
          { title: "Get approved", text: "Our team reviews your profile." },
          { title: "Start working", text: "Receive matched requests." },
        ]}
      />

      <IconCards
        title="Why join"
        items={[
          { icon: "/icons/star.svg", title: "Trusted profile", text: "Ratings build your trust score." },
          { icon: "/icons/wallet.svg", title: "Clear earnings", text: "See every job and payout." },
          { icon: "/icons/pin.svg", title: "Work nearby", text: "Requests match your area." },
        ]}
      />


      <CtaBanner
        title="Ready to apply?"
        text="Tell us about your work."
        primary={{ label: "Join as a professional", href: "/for-professionals/apply", icon: "/icons/home-cta.svg" }}
      />
    </>
  );
}
