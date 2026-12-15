import { PageHeader, ComingSoon } from "@/components/admin/ui";

// A-32 AI Model, Provider & Prompt Registry (AI module not built yet)
export default function AiModelsPage() {
  return (
    <>
      <PageHeader title="AI Registry" text="Models, providers and prompts" />
      <ComingSoon title="Model registry is on the way" text="The AI model, provider and prompt versions in use will be listed here." />
    </>
  );
}
