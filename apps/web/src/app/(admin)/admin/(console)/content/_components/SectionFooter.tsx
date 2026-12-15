"use client";

import { Card, ActivityList } from "@/components/admin/ui";
import { useAdminData } from "@/lib/admin-api";
import { sectionLinks } from "@/data/admin-content";
import { auditActivity, type AuditEntry } from "@/data/admin-staff";

const contentTypes = ["faq", "page", "template", "broadcast"];

// "Recent activity" + "Related records" cards at the bottom of every content/analytics screen
export default function SectionFooter() {
  const { data } = useAdminData<{ items: AuditEntry[] }>("/admin/audit?limit=50", ["settings."]);
  const items = auditActivity((data?.items ?? []).filter((a) => contentTypes.includes(a.target_type)));

  return (
    <div className="mt-4 grid gap-4 lg:grid-cols-2">
      <Card title="Recent activity">
        {items.length ? <ActivityList items={items} /> : <p className="text-[13.5px] text-muted">No content changes yet.</p>}
      </Card>
      <Card title="Related records">
        <ActivityList items={sectionLinks} />
      </Card>
    </div>
  );
}
