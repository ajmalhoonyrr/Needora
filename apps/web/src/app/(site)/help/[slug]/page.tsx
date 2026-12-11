import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import SearchBox from "@/components/ui/SearchBox";
import Chip from "@/components/ui/Chip";
import IconCards from "@/components/sections/IconCards";
import ArticleFeedback from "@/components/ui/ArticleFeedback";
import ContactBox from "@/components/ui/ContactBox";
import { articles, getArticle, topics } from "@/data/help";

// all slugs are built ahead of time, so waiting for params is fine here
export const instant = false;

export function generateStaticParams() {
  return articles.map((a) => ({ slug: a.slug }));
}

export async function generateMetadata(props: PageProps<"/help/[slug]">): Promise<Metadata> {
  const { slug } = await props.params;
  const article = getArticle(slug);
  if (!article) return {};
  return {
    description: article.summary,
    alternates: { canonical: `/help/${slug}` },
  };
}

export default async function ArticlePage(props: PageProps<"/help/[slug]">) {
  const { slug } = await props.params;
  const article = getArticle(slug);
  if (!article) notFound();

  const related = article.related.map(getArticle).filter((a) => a !== undefined);
  const topic = topics.find((t) => t.slug === article.topic);

  return (
    <>
      <section className="bg-canvas py-6">
        <div className="wrap flex flex-col items-center gap-5">
          <form action="/help#questions" className="flex w-full justify-center">
            <SearchBox name="q" placeholder={article.question} />
          </form>
          <div className="flex flex-wrap justify-center gap-2">
            {["payments", "jobs", "account", "safety"].map((slug) => (
              <Chip key={slug} href={`/help?topic=${slug}#questions`} active={slug === article.topic}>
                {topics.find((t) => t.slug === slug)?.name}
              </Chip>
            ))}
          </div>
        </div>
      </section>

      <article className="py-14">
        <div className="mx-auto max-w-[768px] px-6">
          <nav aria-label="Breadcrumb" className="mb-4 flex flex-wrap items-center gap-1.5 text-[13px] text-muted">
            <Link href="/help" className="hover:text-brand">
              Help centre
            </Link>
            {topic && (
              <>
                <span aria-hidden="true">›</span>
                <Link href={`/help?topic=${topic.slug}#questions`} className="hover:text-brand">
                  {topic.name}
                </Link>
              </>
            )}
          </nav>
          <h1 className="font-display text-[30px] leading-10 font-bold text-ink md:text-[36px] md:leading-[44px]">
            {article.question}
          </h1>
          {article.sections.map((section) => (
            <div key={section.heading} className="mt-6">
              <h2 className="font-display text-lg font-semibold text-ink">{section.heading}</h2>
              <p className="mt-3 text-[15px] leading-6 text-muted">{section.body}</p>
            </div>
          ))}

          <div className="mt-10 flex flex-col gap-6 border-t border-line pt-6">
            <ArticleFeedback />
            <ContactBox title="Still need help?" text="Send us a message and we will get back to you." />
          </div>
        </div>
      </article>

      <IconCards
        canvas
        title="Related articles"
        items={related.map((a) => ({
          icon: topics.find((t) => t.slug === a.topic)?.icon ?? "/icons/home-blue.svg",
          title: a.question,
          text: a.summary,
          href: `/help/${a.slug}`,
        }))}
      />
    </>
  );
}
