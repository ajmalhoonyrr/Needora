"use client";

import { PageHeader, Card, DataTable, Pill, RowLink } from "@/components/admin/ui";
import { FilterBar, Tabs, useListFilter } from "@/components/admin/interactive";
import { label, timeAgo, useAdminData } from "@/lib/admin-api";
import { supportTone, type ApiTicket } from "@/data/admin-support";
import LoadNote from "../staff/_components/LoadNote";
import LeadTable from "./_components/LeadTable";

function TicketTable() {
  const { data, loading, error } = useAdminData<{ items: ApiTicket[] }>("/admin/tickets", ["ticket."]);
  // open safety tickets always come first
  const urgent = (t: ApiTicket) => (t.status === "OPEN" ? (t.priority === "HIGH" ? 0 : 1) : 2);
  const rows = [...(data?.items ?? [])].sort((a, b) => urgent(a) - urgent(b));
  const list = useListFilter(rows, (t) => `${t.code} ${t.subject} ${t.user} ${t.topic}`, (t) => label(t.status));

  return (
    <>
      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search ticket, person or topic"
        filters={["All", "Open", "Answered", "Closed"]}
        active={list.filter}
        onFilter={list.setFilter}
      />
      <Card>
        {!data ? (
          <LoadNote loading={loading} error={error} />
        ) : (
          <DataTable
            rows={list.filtered}
            rowKey={(t) => t.id}
            empty="No tickets here."
            columns={[
              { label: "Ticket", cell: (t) => <RowLink href={`/admin/support/${t.id}`}>{t.code}</RowLink> },
              { label: "Subject", cell: (t) => t.subject },
              { label: "From", cell: (t) => t.user ?? "-" },
              { label: "Topic", cell: (t) => (t.priority === "HIGH" ? <Pill tone="red">{t.topic}</Pill> : t.topic) },
              { label: "Sent", cell: (t) => timeAgo(t.created_at) },
              { label: "Status", cell: (t) => <Pill tone={supportTone(t.status)}>{label(t.status)}</Pill> },
            ]}
          />
        )}
      </Card>
    </>
  );
}

// Tickets from the app and messages from the website forms
export default function SupportPage() {
  return (
    <>
      <PageHeader title="Support" text="Tickets from the app and messages from the website" />
      <Tabs
        items={[
          { label: "Tickets", content: <TicketTable /> },
          { label: "Website messages", content: <LeadTable /> },
        ]}
      />
    </>
  );
}
