import type { Metadata } from "next";
import ButtonLink from "@/components/ui/ButtonLink";
import CenterHero from "@/components/sections/CenterHero";
import CtaBanner from "@/components/sections/CtaBanner";
import ServiceBrowser from "./ServiceBrowser";

export const metadata: Metadata = {
  description: "Browse home service categories in Sahiwal and see what each one covers.",
  alternates: { canonical: "/services" },
};

export default function ServicesPage() {
  return (
    <>
      <CenterHero title="Services for every home job" text="Browse categories and see what each one covers.">
        <ButtonLink href="/download" icon="/icons/home-white.svg">
          Get the app
        </ButtonLink>
      </CenterHero>

      <ServiceBrowser />

      <CtaBanner
        title="Cannot find your job?"
        text="Describe it in the app and we will suggest a category."
        primary={{ label: "Get the app", href: "/download", icon: "/icons/home-cta.svg" }}
      />
    </>
  );
}
