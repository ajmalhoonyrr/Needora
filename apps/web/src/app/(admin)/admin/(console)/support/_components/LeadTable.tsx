"use client";

import { useState } from "react";
import { Card, InfoNote, EmptyState } from "@/components/admin/ui";
import { FilterBar, useListFilter } from "@/components/admin/interactive";
import { api, ApiError, label, timeAgo, useAdminData } from "@/lib/admin-api";
import { leadStatuses, type ApiLead } from "@/data/admin-support";
import LoadNote from "../../staff/_components/LoadNote";

const kindNames: Record<string, string> = { PRO: "Wants to join", BUSINESS: "Business", CONTACT: "Contact", waitlist: "Waitlist" };

// what the visitor filled in, only the parts that are there
function details(l: ApiLead) {
  return [l.phone, l.email, l.city, l.category, l.company, ...Object.values(l.extra ?? {})].filter(Boolean).join(" · ");
}

// Messages from the contact, business and join-as-a-professional forms
export default function LeadTable() {
  const { data, loading, error, reload } = useAdminData<{ items: ApiLead[] }>("/admin/website-leads", ["website_lead."]);
  const [failed, setFailed] = useState("");
  const list = useListFilter(data?.items ?? [], (l) => `${l.name} ${details(l)} ${l.message}`, (l) => label(l.status));

  async function setStatus(lead: ApiLead, status: string) {
    setFailed("");
    try {
      await api(`/admin/website-leads/${lead.id}`, { method: "PATCH", body: { status } });
      reload();
    } catch (e) {
      setFailed(e instanceof ApiError ? e.message : "Could not save the status.");
    }
  }

  return (
    <>
      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search name, phone or message"
        filters={["All", "New", "Contacted", "Converted", "Closed"]}
        active={list.filter}
        onFilter={list.setFilter}
      />
      {failed && (
        <div className="mb-3">
          <InfoNote tone="red">{failed}</InfoNote>
        </div>
      )}
      <Card>
        {!data ? (
          <LoadNote loading={loading} error={error} />
        ) : list.filtered.length === 0 ? (
          <EmptyState title="No messages here" text="Messages from the website forms show up here." />
        ) : (
          <ul className="flex flex-col divide-y divide-line">
            {list.filtered.map((l) => (
              <li key={l.id} className="flex flex-col gap-3 py-4 first:pt-0 last:pb-0 md:flex-row md:items-start md:justify-between">
                <div className="min-w-0">
                  <p className="text-[14px] font-semibold text-ink">
                    {l.name} <span className="font-normal text-muted">· {kindNames[l.kind] ?? label(l.kind)}, {timeAgo(l.created_at)}</span>
                  </p>
                  <p className="mt-0.5 text-[13px] break-words text-muted">{details(l)}</p>
                  {l.message && <p className="mt-1.5 text-[13.5px] break-words whitespace-pre-line text-ink">{l.message}</p>}
                </div>
                <select
                  aria-label={`Status of ${l.name}`}
                  value={l.status}
                  onChange={(e) => setStatus(l, e.target.value)}
                  className="min-h-10 shrink-0 rounded-xl border-[1.5px] border-[#d5deef] bg-white px-3 text-[13px] text-ink"
                >
                  {/* people invited by staff start as "Invited" */}
                  {!leadStatuses.includes(l.status) && <option value={l.status}>{label(l.status)}</option>}
                  {leadStatuses.map((s) => (
                    <option key={s} value={s}>
                      {label(s)}
                    </option>
                  ))}
                </select>
              </li>
            ))}
          </ul>
        )}
      </Card>
    </>
  );
}
