import { Card, ActivityList } from "@/components/admin/ui";
import { recentActivity, relatedRecords } from "@/data/admin-staff";

// "Recent activity" + "Related records" row that sits under every staff/settings screen
export default function BottomCards() {
  return (
    <div className="mt-4 grid gap-4 lg:grid-cols-2">
      <Card title="Recent activity">
        <ActivityList items={recentActivity} />
      </Card>
      <Card title="Related records">
        <ActivityList items={relatedRecords} />
      </Card>
    </div>
  );
}
