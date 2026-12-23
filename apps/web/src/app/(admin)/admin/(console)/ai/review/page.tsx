"use client";

import { useState } from "react";
import Link from "next/link";
import { PageHeader, Card, Pill, EmptyState } from "@/components/admin/ui";
import { label, timeAgo, useAdminData } from "@/lib/admin-api";
import { percent, reviewReason, type AiRequest } from "@/data/admin-ai";
import LoadNote from "../../staff/_components/LoadNote";

// A-08 AI Review Queue. Safety cases always come first.
export default function AiReviewPage() {
  const { data, loading, error } = useAdminData<{ items: AiRequest[] }>("/admin/ai/requests?review=PENDING", ["ai."]);
  const [oldestFirst, setOldestFirst] = useState(true);
  const cases = [...(data?.items ?? [])].sort((a, b) => {
    if (a.risk_types.length > 0 !== b.risk_types.length > 0) return a.risk_types.length > 0 ? -1 : 1;
    return oldestFirst ? a.created_at.localeCompare(b.created_at) : b.created_at.localeCompare(a.created_at);
  });

  return (
    <>
      <PageHeader title="AI Review Queue" text="Cases waiting for a staff decision" back={{ href: "/admin/ai", label: "Requests & AI Analyses" }} />
      <Card
        title={data ? `${cases.length} waiting` : "Cases"}
        action={
          <button type="button" onClick={() => setOldestFirst(!oldestFirst)} className="text-[12.5px] font-semibold text-brand-ink hover:underline">
            {oldestFirst ? "Oldest first" : "Newest first"}
          </button>
        }
      >
        {!data ? (
          <LoadNote loading={loading} error={error} />
        ) : cases.length === 0 ? (
          <EmptyState title="Nothing to review" text="Safety risks, unclear requests and changed categories wait here." />
        ) : (
          <ul className="flex flex-col gap-2.5">
            {cases.map((c) => (
              <li key={c.id}>
                <Link href={`/admin/ai/${c.id}`} className="flex items-center justify-between gap-3 rounded-xl bg-canvas px-4 py-3 transition hover:bg-brand-soft">
                  <span className="min-w-0">
                    <span dir="auto" className="block truncate font-display text-[14px] font-semibold text-ink">
                      {c.text}
                    </span>
                    <span className="block text-[12.5px] text-muted">
                      {c.code}, {c.category ?? "no guess"} {percent(c.confidence)}, {timeAgo(c.created_at)}
                    </span>
                  </span>
                  <Pill tone={c.risk_types.length ? "red" : "amber"}>{c.risk_types.length ? c.risk_types.map(label).join(", ") : reviewReason(c)}</Pill>
                </Link>
              </li>
            ))}
          </ul>
        )}
      </Card>
    </>
  );
}
