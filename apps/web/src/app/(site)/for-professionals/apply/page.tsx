import type { Metadata } from "next";
import CenterHero from "@/components/sections/CenterHero";
import InterestForm from "./InterestForm";

export const metadata: Metadata = {
  description: "Tell us about your work and we will contact you with next steps.",
  alternates: { canonical: "/for-professionals/apply" },
};

export default function ApplyPage() {
  return (
    <>
      <CenterHero
        badge="For professionals"
        title="Join Needora as a professional"
        text="Tell us about your work and we will contact you with next steps."
      />
      <section className="bg-canvas pb-[72px]">
        <div className="wrap">
          <InterestForm />
        </div>
      </section>
    </>
  );
}
