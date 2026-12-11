import { PageHeader, Card, DataTable, Pill } from "@/components/admin/ui";
import { registry, configActivity, configRelated } from "@/data/admin-ai";
import BottomCards from "../_components/BottomCards";
import RegisterVersion from "./RegisterVersion";

// A-32 AI Model, Provider & Prompt Registry
export default function AiModelsPage() {
  return (
    <>
      <PageHeader title="AI Registry" text="Models, providers and prompts" actions={<RegisterVersion />} />

      <Card>
        <DataTable
          rows={registry}
          rowKey={(r) => r.name}
          columns={[
            { label: "Name", cell: (r) => <span className="font-semibold text-ink">{r.name}</span> },
            { label: "Provider", cell: (r) => r.provider },
            { label: "Version", cell: (r) => r.version },
            { label: "Use", cell: (r) => r.use },
            { label: "Status", cell: (r) => <Pill tone={r.status === "Active" ? "green" : "amber"}>{r.status}</Pill> },
          ]}
        />
      </Card>

      <BottomCards activity={configActivity} related={configRelated} />
    </>
  );
}
