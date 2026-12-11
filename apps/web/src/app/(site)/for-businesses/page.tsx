import type { Metadata } from "next";
import ButtonLink from "@/components/ui/ButtonLink";
import PageHero from "@/components/sections/PageHero";
import IconCards from "@/components/sections/IconCards";
import CtaBanner from "@/components/sections/CtaBanner";
import ScreenScene from "@/components/sections/ScreenScene";

export const metadata: Metadata = {
  description: "Request trusted professionals for offices, shops and rental properties.",
  alternates: { canonical: "/for-businesses" },
};

const enquiryLink = "/contact?topic=business";

export default function ForBusinessesPage() {
  return (
    <>
      <PageHero
        badge="Coming soon"
        title="Home services for your business"
        text="Request trusted professionals for offices, shops and rental properties."
        visual={
          <ScreenScene
            phones={[{ src: "/images/app/figma-my-jobs.png", alt: "My jobs in the Needora app with active, quoted and completed work" }]}
            card={{ icon: "clock", title: "Every job in one view", text: "Track requests across sites" }}
            priority
          />
        }
      >
        <ButtonLink href={enquiryLink} icon="/icons/home-white.svg">
          Register interest
        </ButtonLink>
      </PageHero>

      <IconCards
        title="Planned for businesses"
        items={[
          { icon: "/icons/home-blue.svg", title: "Multiple locations", text: "Manage jobs across sites." },
          { icon: "/icons/home-blue.svg", title: "Invoices", text: "Download job records." },
          { icon: "/icons/user.svg", title: "Team access", text: "Add colleagues to your account." },
        ]}
      />


      <CtaBanner
        title="Interested?"
        text="Leave your details and we will keep you updated."
        primary={{ label: "Register interest", href: enquiryLink, icon: "/icons/home-cta.svg" }}
      />
    </>
  );
}
