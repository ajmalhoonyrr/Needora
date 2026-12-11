import { Card, ActivityList } from "@/components/admin/ui";
import { sectionActivity, sectionLinks } from "@/data/admin-content";

// "Recent activity" + "Related records" cards at the bottom of every content/analytics screen
export default function SectionFooter() {
  return (
    <div className="mt-4 grid gap-4 lg:grid-cols-2">
      <Card title="Recent activity">
        <ActivityList items={sectionActivity} />
      </Card>
      <Card title="Related records">
        <ActivityList items={sectionLinks} />
      </Card>
    </div>
  );
}
