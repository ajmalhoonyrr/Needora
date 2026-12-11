import { PageHeader, ButtonLink, Card, DataTable, Pill, RowLink } from "@/components/admin/ui";
import { Tabs } from "@/components/admin/interactive";
import { templates, templateStatusTone, broadcasts, helpRows } from "@/data/admin-content";
import SectionFooter from "./_components/SectionFooter";

// A-16 Notifications & Content
export default function ContentPage() {
  return (
    <>
      <PageHeader
        title="Notifications & Content"
        text="Templates, broadcasts and pages"
        actions={
          <ButtonLink href="/admin/content/broadcast" variant="primary" icon="megaphone">
            Send broadcast
          </ButtonLink>
        }
      />

      <Card>
        <Tabs
          items={[
            {
              label: "Templates",
              content: (
                <DataTable
                  rows={templates}
                  rowKey={(t) => t.id}
                  columns={[
                    { label: "Template", cell: (t) => <RowLink href={`/admin/content/templates/${t.id}`}>{t.name}</RowLink> },
                    { label: "Channel", cell: (t) => t.channel },
                    { label: "Language", cell: (t) => t.languages },
                    { label: "Updated", cell: (t) => t.updated },
                    { label: "Status", cell: (t) => <Pill tone={templateStatusTone[t.status]}>{t.status}</Pill> },
                  ]}
                />
              ),
            },
            {
              label: "Broadcasts",
              content: (
                <DataTable
                  rows={broadcasts}
                  rowKey={(b) => b.id}
                  columns={[
                    { label: "Broadcast", cell: (b) => <span className="font-semibold text-ink">{b.title}</span> },
                    { label: "Audience", cell: (b) => b.audience },
                    { label: "Channel", cell: (b) => b.channel },
                    { label: "When", cell: (b) => b.when },
                    { label: "Status", cell: (b) => <Pill tone={b.tone}>{b.status}</Pill> },
                  ]}
                />
              ),
            },
            {
              label: "Pages & FAQ",
              content: (
                <DataTable
                  rows={helpRows}
                  rowKey={(r) => r.question}
                  columns={[
                    {
                      label: "Article",
                      cell: (r) => (r.editable ? <RowLink href="/admin/content/pages">{r.question}</RowLink> : <span className="font-semibold text-ink">{r.question}</span>),
                    },
                    { label: "Category", cell: (r) => r.category },
                    { label: "Status", cell: (r) => <Pill tone={r.status === "Draft" ? "amber" : "green"}>{r.status}</Pill> },
                  ]}
                />
              ),
            },
          ]}
        />
      </Card>

      <SectionFooter />
    </>
  );
}
