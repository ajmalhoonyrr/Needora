import type { Metadata } from "next";
import { Suspense } from "react";
import CenterHero from "@/components/sections/CenterHero";
import IconCards from "@/components/sections/IconCards";
import { contact } from "@/data/site";
import ContactForm from "./ContactForm";

export const metadata: Metadata = {
  description: "Send us a message and we will get back to you.",
  alternates: { canonical: "/contact" },
};

// short names used in links, e.g. /contact?topic=business
const topicFromLink: Record<string, string> = {
  business: "Business enquiry",
  professional: "Joining as a professional",
  job: "Help with a job",
};

async function ContactFormFromUrl({ searchParams }: { searchParams: PageProps<"/contact">["searchParams"] }) {
  const { topic } = await searchParams;
  const initialTopic = typeof topic === "string" ? (topicFromLink[topic] ?? "") : "";
  return <ContactForm initialTopic={initialTopic} />;
}

export default function ContactPage(props: PageProps<"/contact">) {
  return (
    <>
      <CenterHero title="Contact us" text="Send us a message and we will get back to you." />

      <section className="bg-canvas pb-[72px]">
        <div className="wrap">
          <Suspense fallback={<ContactForm />}>
            <ContactFormFromUrl searchParams={props.searchParams} />
          </Suspense>
        </div>
      </section>

      <IconCards
        title="Other ways to reach us"
        items={[
          { icon: "/icons/chat.svg", title: "Email", text: contact.email, href: `mailto:${contact.email}` },
          { icon: "/icons/pin.svg", title: "Location", text: contact.location },
          { icon: "/icons/clock.svg", title: "Response time", text: contact.responseTime },
        ]}
      />

    </>
  );
}
