"use client";

import Link from "next/link";
import { useId, useState } from "react";

export type Faq = { question: string; answer: string; href?: string };

export default function FaqList({ items }: { items: Faq[] }) {
  // first one open by default, like the design
  const [open, setOpen] = useState<number | null>(0);
  const baseId = useId();

  return (
    <div className="mx-auto flex w-full max-w-[820px] flex-col gap-3">
      {items.map((item, i) => {
        const isOpen = open === i;
        const panelId = `${baseId}-faq-${i}`;

        return (
          <div
            key={item.question}
            className={`rounded-2xl border bg-white transition-colors ${isOpen ? "border-brand/30 shadow-card" : "border-line hover:border-brand/20"}`}
          >
            <h3>
              <button
                type="button"
                onClick={() => setOpen(isOpen ? null : i)}
                aria-expanded={isOpen}
                aria-controls={panelId}
                className="flex w-full items-center justify-between gap-4 px-5 py-[18px] text-left md:px-6"
              >
                <span className="font-display text-[15px] font-semibold text-ink md:text-base">{item.question}</span>
                <span
                  className={`flex size-8 shrink-0 items-center justify-center rounded-full transition-[transform,background-color] duration-300 ${isOpen ? "rotate-180 bg-brand text-white" : "bg-brand-soft text-brand"}`}
                >
                  <svg viewBox="0 0 24 24" className="size-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="m6 9 6 6 6-6" />
                  </svg>
                </span>
              </button>
            </h3>

            {/* grid rows 0fr -> 1fr gives a smooth height animation without measuring */}
            <div
              id={panelId}
              className={`grid transition-[grid-template-rows] duration-300 ease-out ${isOpen ? "grid-rows-[1fr]" : "grid-rows-[0fr]"}`}
            >
              <div className="overflow-hidden" inert={!isOpen}>
                <div className="px-5 pb-5 text-sm leading-[22px] text-muted md:px-6">
                  <p>{item.answer}</p>
                  {item.href && (
                    <Link href={item.href} className="mt-2 inline-flex min-h-8 items-center gap-1 font-semibold text-brand hover:underline">
                      Read the full article
                      <span aria-hidden="true">→</span>
                    </Link>
                  )}
                </div>
              </div>
            </div>
          </div>
        );
      })}
    </div>
  );
}
