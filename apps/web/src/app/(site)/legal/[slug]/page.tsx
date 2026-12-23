import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { getLegalDoc, legalDocs } from "@/data/legal";
import PolicyText from "@/components/sections/PolicyText";
import ContactBox from "@/components/ui/ContactBox";

// all slugs are built ahead of time, so waiting for params is fine here
export const instant = false;

export function generateStaticParams() {
  return legalDocs.map((d) => ({ slug: d.slug }));
}

export async function generateMetadata(props: PageProps<"/legal/[slug]">): Promise<Metadata> {
  const { slug } = await props.params;
  const doc = getLegalDoc(slug);
  return doc ? { alternates: { canonical: `/legal/${slug}` } } : {};
}

export default async function LegalPage(props: PageProps<"/legal/[slug]">) {
  const { slug } = await props.params;
  const doc = getLegalDoc(slug);
  if (!doc) notFound();

  return (
    <PolicyText slug={slug === "cancellation-policy" ? "cancellation" : slug}>
      <section className="py-14">
        <div className="wrap flex flex-col gap-10 lg:flex-row lg:gap-16">
          <article className="max-w-[768px] flex-1">
            <h1 className="font-display text-[30px] leading-10 font-bold text-ink md:text-[36px] md:leading-[44px]">
              {doc.title}
            </h1>
            <p className="mt-2 text-[13px] text-muted">
              Version {doc.version} · Last updated: {doc.effective}
            </p>
            {doc.sections.map((section, i) => (
              <div key={section.heading} id={`section-${i + 1}`} className="mt-6 scroll-mt-24">
                <h2 className="font-display text-lg font-semibold text-ink">
                  {i + 1}. {section.heading}
                </h2>
                <p className="mt-3 text-[15px] leading-6 text-muted">{section.body}</p>
              </div>
            ))}

            <div className="mt-10">
              <ContactBox title="Questions about this document?" text="Send us a message and our team will explain." />
            </div>
          </article>

          {/* sticks beside the text on desktop so the section list stays in reach */}
          <aside className="flex flex-col gap-8 lg:sticky lg:top-28 lg:w-[260px] lg:self-start">
            <div className="hidden lg:block">
              <p className="font-display text-sm font-semibold text-ink">On this page</p>
              <ul className="mt-2 flex flex-col border-l border-line text-sm">
                {doc.sections.map((section, i) => (
                  <li key={section.heading}>
                    <a
                      href={`#section-${i + 1}`}
                      className="-ml-px block border-l border-transparent py-1.5 pl-3 text-muted hover:border-brand hover:text-ink"
                    >
                      {section.heading}
                    </a>
                  </li>
                ))}
              </ul>
            </div>

            <div>
              <p className="font-display text-sm font-semibold text-ink">Other documents</p>
              <ul className="mt-2 flex flex-col text-sm">
                {legalDocs.map((d) => (
                  <li key={d.slug}>
                    <Link
                      href={`/legal/${d.slug}`}
                      className={`block py-2 lg:py-1.5 ${d.slug === doc.slug ? "font-semibold text-brand" : "text-muted hover:text-ink"}`}
                    >
                      {d.title}
                    </Link>
                  </li>
                ))}
                <li>
                  <Link href="/cookies" className="block py-2 text-muted hover:text-ink lg:py-1.5">
                    Cookie preferences
                  </Link>
                </li>
              </ul>
            </div>
          </aside>
        </div>
      </section>
    </PolicyText>
  );
}
