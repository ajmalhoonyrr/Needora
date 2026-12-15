import { PageHeader, ComingSoon } from "@/components/admin/ui";

// A-33 AI Safety Rules & Thresholds (AI module not built yet)
export default function AiSafetyPage() {
  return (
    <>
      <PageHeader title="Safety Rules & Thresholds" text="When AI must hand over to people" />
      <ComingSoon
        title="AI thresholds are on the way"
        text="Confidence limits and hand-over rules will be set here. The safety keyword check (gas, fire, shock) already runs on every request."
      />
    </>
  );
}
