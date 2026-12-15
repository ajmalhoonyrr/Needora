"use client";

import { Card, ActivityList } from "@/components/admin/ui";
import { useAdminData } from "@/lib/admin-api";
import { catalogueLinks } from "@/data/admin-catalogue";
import { auditActivity, type AuditEntry } from "@/data/admin-staff";

// "Recent activity" + "Related records" cards that close most catalogue screens
export default function CatalogueFooter() {
  const { data } = useAdminData<{ items: AuditEntry[] }>("/admin/audit?target_type=category&limit=20", ["catalogue."]);
  const items = auditActivity(data?.items ?? []);

  return (
    <div className="mt-4 grid gap-4 lg:grid-cols-2">
      <Card title="Recent activity">
        {items.length ? <ActivityList items={items} /> : <p className="text-[13.5px] text-muted">No catalogue changes yet.</p>}
      </Card>
      <Card title="Related records">
        <ActivityList items={catalogueLinks} />
      </Card>
    </div>
  );
}
