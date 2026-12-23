import type { Metadata } from "next";
import { Suspense } from "react";
import Link from "next/link";
import SearchBox from "@/components/ui/SearchBox";
import Chip from "@/components/ui/Chip";
import CenterHero from "@/components/sections/CenterHero";
import IconCards from "@/components/sections/IconCards";
import FaqSection from "@/components/sections/FaqSection";
import MoreQuestions from "@/components/sections/MoreQuestions";
import CtaBanner from "@/components/sections/CtaBanner";
import { articles, popularSlugs, topics } from "@/data/help";

export const metadata: Metadata = {
  description: "Search for answers or browse by topic.",
  alternates: { canonical: "/help" },
};

const quickTopics = ["payments", "jobs", "account", "safety"];

type SearchParams = PageProps<"/help">["searchParams"];

// Search box, topics and the question list all depend on ?q= and ?topic=
function HelpSearch({ q, topic }: { q: string; topic: string }) {
  const activeTopic = topics.find((t) => t.slug === topic);

  let list = articles.filter((a) => popularSlugs.includes(a.slug));
  let listTitle = "Popular questions";

  if (q || activeTopic) {
    const words = q.toLowerCase();
    list = articles.filter(
      (a) =>
        (!activeTopic || a.topic === activeTopic.slug) &&
        (!words || `${a.question} ${a.summary}`.toLowerCase().includes(words)),
    );
    listTitle = q ? `Results for "${q}"` : activeTopic!.name;
  }

  return (
    <>
      <section className="bg-canvas pt-2 pb-12">
        <div className="wrap flex flex-col items-center gap-5">
          <form action="/help#questions" className="flex w-full justify-center">
            <SearchBox name="q" defaultValue={q} placeholder="Search help articles" />
          </form>
          <div className="flex flex-wrap justify-center gap-2">
            {quickTopics.map((slug) => (
              <Chip key={slug} href={`/help?topic=${slug}#questions`} active={slug === topic}>
                {topics.find((t) => t.slug === slug)?.name}
              </Chip>
            ))}
          </div>
        </div>
      </section>

      <IconCards
        title="Browse by topic"
        items={topics.map((t) => ({ icon: t.icon, title: t.name, text: t.text, href: `/help?topic=${t.slug}#questions` }))}
      />

      <div id="questions" className="scroll-mt-24">
        {list.length > 0 ? (
          <FaqSection
            title={listTitle}
            items={list.map((a) => ({ question: a.question, answer: a.summary, href: `/help/${a.slug}` }))}
          />
        ) : (
          <section className="bg-canvas py-[72px] text-center">
            <div className="wrap">
              <h2 className="font-display text-[28px] font-bold text-ink">No help article for &quot;{q}&quot;</h2>
              <p className="mt-3 text-[15px] text-muted">
                Try a different word, or{" "}
                <Link href="/contact" className="font-semibold text-brand hover:underline">
                  contact our team
                </Link>
                .
              </p>
            </div>
          </section>
        )}
        {!activeTopic && <MoreQuestions q={q} />}
        {(q || activeTopic) && list.length > 0 && (
          <p className="bg-canvas pb-10 text-center text-sm">
            <Link href="/help#questions" className="font-semibold text-brand hover:underline">
              Clear search
            </Link>
          </p>
        )}
      </div>
    </>
  );
}

async function HelpSearchFromUrl({ searchParams }: { searchParams: SearchParams }) {
  const params = await searchParams;
  const q = typeof params.q === "string" ? params.q.trim() : "";
  const topic = typeof params.topic === "string" ? params.topic : "";
  return <HelpSearch q={q} topic={topic} />;
}

export default function HelpPage(props: PageProps<"/help">) {
  return (
    <>
      <CenterHero title="How can we help?" text="Search for answers or browse by topic." />

      <Suspense fallback={<HelpSearch q="" topic="" />}>
        <HelpSearchFromUrl searchParams={props.searchParams} />
      </Suspense>

      <CtaBanner
        title="Still need help?"
        text="Our team is happy to assist."
        primary={{ label: "Contact us", href: "/contact", icon: "/icons/chat-small.svg" }}
      />

    </>
  );
}
