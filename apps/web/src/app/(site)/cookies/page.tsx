import type { Metadata } from "next";
import CenterHero from "@/components/sections/CenterHero";
import CookieChoices from "./CookieChoices";

export const metadata: Metadata = {
  description: "Choose which optional cookies we may use.",
  alternates: { canonical: "/cookies" },
};

export default function CookiesPage() {
  return (
    <>
      <CenterHero title="Your privacy choices" text="Choose which optional cookies we may use." />
      <section className="bg-canvas pb-[72px]">
        <div className="wrap">
          <CookieChoices />
        </div>
      </section>
    </>
  );
}
