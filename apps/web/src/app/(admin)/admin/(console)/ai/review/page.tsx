"use client";

import { useState } from "react";
import Link from "next/link";
import { PageHeader, Card, Pill, StatCard } from "@/components/admin/ui";
import { ToastButton } from "@/components/admin/interactive";
import { reviewStats, reviewCases, caseActivity, caseRelated } from "@/data/admin-ai";
import BottomCards from "../_components/BottomCards";

// A-08 AI Review Queue
export default function AiReviewPage() {
  const [oldestFirst, setOldestFirst] = useState(true);
  const cases = [...reviewCases].sort((a, b) => (oldestFirst ? b.waitingMin - a.waitingMin : a.waitingMin - b.waitingMin));

  return (
    <>
      <PageHeader
        title="AI Review Queue"
        text="Cases waiting for a human decision"
        actions={<ToastButton label="Assign to me" variant="primary" message="Next 3 cases assigned to you" />}
      />

      <div className="mb-4 grid grid-cols-2 gap-3 sm:grid-cols-3 sm:gap-3.5">
        {reviewStats.map((s) => (
          <StatCard key={s.label} {...s} />
        ))}
      </div>

      <Card
        title="Cases"
        action={
          <button type="button" onClick={() => setOldestFirst(!oldestFirst)} className="text-[12.5px] font-semibold text-brand-ink hover:underline">
            {oldestFirst ? "Oldest first" : "Newest first"}
          </button>
        }
      >
        <ul className="flex flex-col gap-2.5">
          {cases.map((c) => (
            <li key={c.id}>
              <Link
                href={`/admin/ai/${c.id}`}
                className="flex items-center justify-between gap-3 rounded-xl bg-canvas px-4 py-3 transition hover:bg-brand-soft"
              >
                <span className="min-w-0">
                  <span className="block font-display text-[14px] font-semibold text-ink">
                    {c.id} · {c.title}
                  </span>
                  <span className="block text-[12.5px] text-muted">{c.reason}</span>
                </span>
                <Pill tone={c.risk === "High risk" ? "red" : "amber"}>{c.risk}</Pill>
              </Link>
            </li>
          ))}
        </ul>
      </Card>

      <BottomCards activity={caseActivity} related={caseRelated("REQ-2040", "CUS-0418")} />
    </>
  );
}
