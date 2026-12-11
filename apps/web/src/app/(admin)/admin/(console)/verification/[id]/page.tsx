import { notFound } from "next/navigation";
import { Card, ActivityList } from "@/components/admin/ui";
import { verificationCases, getCase, proActivity, proRelated } from "@/data/admin-pros";
import EvidenceWorkspace from "../_components/EvidenceWorkspace";

// demo ids are known ahead of time
export const instant = false;

export function generateStaticParams() {
  return verificationCases.map((c) => ({ id: c.id }));
}

// A-22 Verification evidence viewer
export default async function EvidencePage(props: PageProps<"/admin/verification/[id]">) {
  const { id } = await props.params;
  const item = getCase(id);
  if (!item) notFound();

  return (
    <>
      <EvidenceWorkspace item={item} />
      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={proActivity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={proRelated} />
        </Card>
      </div>
    </>
  );
}
