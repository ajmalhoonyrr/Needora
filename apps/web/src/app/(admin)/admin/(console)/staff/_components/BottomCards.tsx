"use client";

import { Card, ActivityList } from "@/components/admin/ui";
import { useAdminData } from "@/lib/admin-api";
import { auditActivity, relatedRecords, type AuditEntry } from "@/data/admin-staff";

// "Recent activity" + "Related records" row that sits under every staff/settings screen
export default function BottomCards() {
  const { data } = useAdminData<{ items: AuditEntry[] }>("/admin/audit?limit=20", ["settings.", "account."]);
  const entries = data?.items ?? [];
  const latest = entries[0];
  const links = latest
    ? [{ title: "Last change", text: "Open the latest audit event", meta: "View", href: `/admin/staff/audit/${latest.id}` }, ...relatedRecords]
    : relatedRecords;

  return (
    <div className="mt-4 grid gap-4 lg:grid-cols-2">
      <Card title="Recent activity">
        {entries.length ? <ActivityList items={auditActivity(entries)} /> : <p className="text-[13.5px] text-muted">No changes recorded yet.</p>}
      </Card>
      <Card title="Related records">
        <ActivityList items={links} />
      </Card>
    </div>
  );
}
