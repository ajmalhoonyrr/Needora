"use client";

import { useEffect, useState } from "react";
import ContactBox from "@/components/ui/ContactBox";
import { getPublic } from "@/lib/api";

type ApiPage = { title: string; body: string; version: number; updated_at: string };

// The built-in policy is passed as children. Once the team publishes its own text
// from the admin portal (version 2 and up), that one is shown instead.
export default function PolicyText({ slug, children }: { slug: string; children: React.ReactNode }) {
  const [page, setPage] = useState<ApiPage | null>(null);

  useEffect(() => {
    getPublic<ApiPage>(`/pages/${slug}`).then(setPage);
  }, [slug]);

  if (!page || page.version < 2) return children;

  const updated = new Date(page.updated_at).toLocaleDateString("en-GB", { day: "numeric", month: "long", year: "numeric" });
  return (
    <section className="py-14">
      <article className="wrap">
        <div className="max-w-[768px]">
          <h1 className="font-display text-[30px] leading-10 font-bold text-ink md:text-[36px] md:leading-[44px]">{page.title}</h1>
          <p className="mt-2 text-[13px] text-muted">
            Version {page.version} · Last updated: {updated}
          </p>
          <p className="mt-6 text-[15px] leading-6 whitespace-pre-line text-muted">{page.body}</p>
          <div className="mt-10">
            <ContactBox title="Questions about this document?" text="Send us a message and our team will explain." />
          </div>
        </div>
      </article>
    </section>
  );
}
