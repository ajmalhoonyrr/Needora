"use client";

import { PageHeader, ButtonLink, Card, DataTable, Pill, RowLink } from "@/components/admin/ui";
import { Tabs } from "@/components/admin/interactive";
import { label, timeAgo, useAdminData } from "@/lib/admin-api";
import { templateStatus, templateStatusTone, type Template, type ApiBroadcast, type ApiFaq, type ApiPage } from "@/data/admin-content";
import SectionFooter from "./_components/SectionFooter";
import LoadNote from "../staff/_components/LoadNote";

type HelpRow = { key: string; title: string; category: string; published: boolean; href: string };

// A-16 Notifications & Content
export default function ContentPage() {
  const templates = useAdminData<{ items: Template[] }>("/admin/templates");
  const broadcasts = useAdminData<{ items: ApiBroadcast[] }>("/admin/broadcasts");
  const faqs = useAdminData<{ items: ApiFaq[] }>("/admin/faqs");
  const pages = useAdminData<{ items: ApiPage[] }>("/admin/pages");

  // FAQs and policy pages share the last tab
  const helpRows: HelpRow[] = [
    ...(faqs.data?.items ?? []).map((f) => ({ key: f.id, title: f.question, category: f.topic, published: f.is_published, href: `/admin/content/pages?faq=${f.id}` })),
    ...(pages.data?.items ?? []).map((p) => ({ key: p.slug, title: p.title, category: `Page · v${p.version}`, published: true, href: `/admin/content/pages?page=${p.slug}` })),
  ];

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
              content: !templates.data ? (
                <LoadNote loading={templates.loading} error={templates.error} />
              ) : (
                <DataTable
                  rows={templates.data.items}
                  rowKey={(t) => t.key}
                  columns={[
                    { label: "Template", cell: (t) => <RowLink href={`/admin/content/templates/${t.key}`}>{label(t.key)}</RowLink> },
                    { label: "Channel", cell: () => "Push" },
                    { label: "Title", cell: (t) => t.title },
                    { label: "Status", cell: (t) => <Pill tone={templateStatusTone[templateStatus(t)]}>{templateStatus(t)}</Pill> },
                  ]}
                />
              ),
            },
            {
              label: "Broadcasts",
              content: !broadcasts.data ? (
                <LoadNote loading={broadcasts.loading} error={broadcasts.error} />
              ) : broadcasts.data.items.length === 0 ? (
                <p className="py-6 text-center text-[13.5px] text-muted">No broadcasts sent yet.</p>
              ) : (
                <DataTable
                  rows={broadcasts.data.items}
                  rowKey={(b) => b.id}
                  columns={[
                    { label: "Broadcast", cell: (b) => <span className="font-semibold text-ink">{b.title}</span> },
                    { label: "Audience", cell: (b) => label(b.audience) },
                    { label: "Channel", cell: () => "Push" },
                    { label: "When", cell: (b) => timeAgo(b.created_at) },
                    { label: "Status", cell: (b) => <Pill tone="green">{`Sent · ${b.sent_count}`}</Pill> },
                  ]}
                />
              ),
            },
            {
              label: "Pages & FAQ",
              content: !faqs.data || !pages.data ? (
                <LoadNote loading={faqs.loading || pages.loading} error={faqs.error ?? pages.error} />
              ) : (
                <>
                  <div className="mb-3 flex justify-end">
                    <RowLink href="/admin/content/pages">Add FAQ</RowLink>
                  </div>
                  <DataTable
                    rows={helpRows}
                    rowKey={(r) => r.key}
                    columns={[
                      { label: "Article", cell: (r) => <RowLink href={r.href}>{r.title}</RowLink> },
                      { label: "Category", cell: (r) => r.category },
                      { label: "Status", cell: (r) => <Pill tone={r.published ? "green" : "amber"}>{r.published ? "Published" : "Draft"}</Pill> },
                    ]}
                  />
                </>
              ),
            },
          ]}
        />
      </Card>

      <SectionFooter />
    </>
  );
}
