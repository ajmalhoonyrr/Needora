"use client";

import { useState } from "react";
import SearchBox from "@/components/ui/SearchBox";
import Chip from "@/components/ui/Chip";
import IconCards from "@/components/sections/IconCards";
import { categories } from "@/data/categories";

export default function ServiceBrowser() {
  const [query, setQuery] = useState("");

  const q = query.trim().toLowerCase();
  const results = categories.filter(
    (c) =>
      !q ||
      c.name.toLowerCase().includes(q) ||
      c.short.toLowerCase().includes(q) ||
      c.covers.some((item) => item.title.toLowerCase().includes(q)),
  );

  return (
    <>
      <section className="bg-canvas pt-6 pb-12">
        <div className="wrap flex flex-col items-center gap-5">
          <SearchBox value={query} onChange={setQuery} placeholder="Search services" />
          <div className="flex flex-wrap justify-center gap-2">
            {categories.map((c) => (
              <Chip key={c.slug} href={`/services/${c.slug}`}>
                {c.name}
              </Chip>
            ))}
          </div>
        </div>
      </section>

      <IconCards
        title="All categories"
        items={results.map((c) => ({ icon: c.icon, title: c.name, text: c.short, href: `/services/${c.slug}` }))}
      >
        {results.length === 0 && (
          <p className="text-center text-[15px] text-muted">
            No service matches &quot;{query}&quot;. Describe it in the app and we will suggest a category.
          </p>
        )}
      </IconCards>
    </>
  );
}
