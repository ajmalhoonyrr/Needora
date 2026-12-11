import { Card, ActivityList } from "@/components/admin/ui";
import { catalogueActivity, catalogueLinks } from "@/data/admin-catalogue";

// "Recent activity" + "Related records" cards that close most catalogue screens
export default function CatalogueFooter() {
  return (
    <div className="mt-4 grid gap-4 lg:grid-cols-2">
      <Card title="Recent activity">
        <ActivityList items={catalogueActivity} />
      </Card>
      <Card title="Related records">
        <ActivityList items={catalogueLinks} />
      </Card>
    </div>
  );
}
