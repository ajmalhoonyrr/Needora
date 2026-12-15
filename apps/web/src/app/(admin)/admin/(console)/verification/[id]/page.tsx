"use client";

import { useParams } from "next/navigation";
import { Card, ActivityList, PageHeader, InfoNote } from "@/components/admin/ui";
import { proRelated, auditActivity, type AdminProDetail } from "@/data/admin-pros";
import { useAdminData } from "@/lib/admin-api";
import EvidenceWorkspace from "../_components/EvidenceWorkspace";

// A-22 Verification evidence viewer
export default function EvidencePage() {
  const { id } = useParams<{ id: string }>();
  const { data: pro, error, reload } = useAdminData<AdminProDetail>(`/admin/professionals/${id}`, ["verification."]);

  if (!pro) {
    return (
      <>
        <PageHeader title="Evidence Viewer" back={{ href: "/admin/verification", label: "Verification Queue" }} />
        <InfoNote tone={error ? "red" : "blue"}>{error ? error.message : "Loading application..."}</InfoNote>
      </>
    );
  }

  return (
    <>
      <EvidenceWorkspace pro={pro} onChange={reload} />
      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={auditActivity([...pro.review_history].reverse().slice(0, 4))} />
        </Card>
        <Card title="Related records">
          <ActivityList items={proRelated} />
        </Card>
      </div>
    </>
  );
}
