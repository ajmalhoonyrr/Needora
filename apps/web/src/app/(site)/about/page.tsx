import type { Metadata } from "next";
import ButtonLink from "@/components/ui/ButtonLink";
import PageHero from "@/components/sections/PageHero";
import CheckSplit from "@/components/sections/CheckSplit";
import IconCards from "@/components/sections/IconCards";
import { contact } from "@/data/site";
import ScreenScene from "@/components/sections/ScreenScene";

export const metadata: Metadata = {
  description: "We connect people with trusted professionals for everyday home jobs.",
  alternates: { canonical: "/about" },
};

export default function AboutPage() {
  return (
    <>
      <PageHero
        badge="About"
        title="About Needora"
        text="We connect people with trusted professionals for everyday home jobs."
        visual={
          <ScreenScene
            phones={[
              { src: "/images/app/figma-home.png", alt: "Needora customer app home screen" },
              { src: "/images/app/figma-pro-dashboard.png", alt: "Needora professional app dashboard" },
            ]}
            card={{ icon: "check", tone: "bg-[#16a34a]", title: "Customers and professionals", text: "Connected in one place" }}
            priority
          />
        }
      >
        <ButtonLink href="/contact" icon="/icons/chat-small.svg" variant="outline">
          Contact us
        </ButtonLink>
      </PageHero>

      <CheckSplit
        title="Our mission"
        text="Make finding reliable help simple, safe and transparent for everyone."
        points={[
          "Built at COMSATS Sahiwal as a final year project",
          "Designed for customers and professionals",
          "Focused on trust and clarity",
        ]}
        visual={
          <ScreenScene
            phones={[{ src: "/images/app/figma-quote-review.png", alt: "Needora app showing a clear quote with labour and parts to approve" }]}
            card={{ icon: "wallet", tone: "bg-[#f59e0b]", title: "Clear prices", text: "Approve the quote before work" }}
          />
        }
      />

      <IconCards
        title="Contact"
        items={[
          { icon: "/icons/home-blue.svg", title: "Email", text: contact.email },
          { icon: "/icons/clock.svg", title: "Response time", text: contact.responseTime },
          { icon: "/icons/pin.svg", title: "Location", text: contact.location },
        ]}
      />

      <IconCards
        title="Legal"
        items={[
          { icon: "/icons/home-blue.svg", title: "Terms of use", text: "How the service works.", href: "/legal/terms" },
          { icon: "/icons/shield.svg", title: "Privacy policy", text: "How we handle your data.", href: "/legal/privacy" },
          { icon: "/icons/home-blue.svg", title: "Cookie policy", text: "Your cookie choices.", href: "/cookies" },
        ]}
      />

    </>
  );
}
