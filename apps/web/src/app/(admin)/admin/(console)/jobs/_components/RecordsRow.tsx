import { Card, ActivityList } from "@/components/admin/ui";

type Item = { title: string; text?: string; meta?: string; href?: string };

// "Recent activity" + "Related records" pair that closes most job and dispute screens in Figma
export default function RecordsRow({ activity, related }: { activity: Item[]; related: Item[] }) {
  return (
    <div className="mt-4 grid gap-4 lg:grid-cols-2">
      <Card title="Recent activity">
        <ActivityList items={activity} />
      </Card>
      <Card title="Related records">
        <ActivityList items={related} />
      </Card>
    </div>
  );
}
