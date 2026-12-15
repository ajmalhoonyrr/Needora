import { PageHeader, ComingSoon } from "@/components/admin/ui";

// A-31 AI Request Case Detail (AI module not built yet)
export default function AiCasePage() {
  return (
    <>
      <PageHeader title="AI Case" text="Customer request and model output" back={{ href: "/admin/ai", label: "Requests & AI Analyses" }} />
      <ComingSoon title="Case details are on the way" text="The AI result for each request will be shown here once the AI module is live." />
    </>
  );
}
