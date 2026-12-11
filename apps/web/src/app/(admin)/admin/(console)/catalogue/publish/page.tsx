import { PageHeader, Card, InfoNote, Split } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { releaseChanges, releaseSteps } from "@/data/admin-catalogue";
import CatalogueFooter from "../_components/CatalogueFooter";

const signStyle = { "+": "bg-[#e8f7f0] text-[#027a50]", "-": "bg-[#fdecec] text-[#b42318]", "": "bg-[#eef2f8] text-muted" };

// A-30 Catalogue publish preview & rollback
export default function PublishPage() {
  return (
    <>
      <PageHeader
        title="Publish Preview"
        text="Review v12 before it goes live"
        back={{ href: "/admin/catalogue/categories", label: "Versions" }}
        actions={
          <>
            <ConfirmAction label="Rollback" variant="danger" title="Roll back to v11" text="v11 goes back live in all apps. Past jobs keep their history. A reason is required for the audit log." done="Rolled back to v11" />
            <ConfirmAction label="Publish v12" variant="primary" title="Publish catalogue v12" text="Customers, professionals and the AI service get the new catalogue. A reason is required for the audit log." done="v12 sent for publish approval" />
          </>
        }
      />

      <Split
        side={
          <Card title="Release steps">
            <ol className="flex flex-col gap-3">
              {releaseSteps.map((step, i) => (
                <li key={step.title} className="flex items-center gap-3">
                  <span
                    className={`flex size-7 shrink-0 items-center justify-center rounded-full text-[12px] font-semibold ${
                      step.done ? "bg-[#019762] text-white" : "border-[1.5px] border-[#d5deef] text-muted"
                    }`}
                  >
                    {step.done ? "✓" : i + 1}
                  </span>
                  <span>
                    <span className="block text-[13.5px] font-medium text-ink">{step.title}</span>
                    {step.text && <span className="block text-[12px] text-muted">{step.text}</span>}
                  </span>
                  <span className="sr-only">{step.done ? "(done)" : "(next)"}</span>
                </li>
              ))}
            </ol>
            <div className="mt-4">
              <InfoNote>Rollback to v11 is available for 30 days.</InfoNote>
            </div>
          </Card>
        }
      >
        <Card title="Changes in v12">
          <ul className="flex flex-col gap-2.5">
            {releaseChanges.map((change) => (
              <li key={change.text} className="flex items-center gap-3 text-[13.5px] text-ink">
                <span aria-hidden="true" className={`flex size-6 shrink-0 items-center justify-center rounded-md font-semibold ${signStyle[change.sign]}`}>
                  {change.sign || "="}
                </span>
                {change.text}
              </li>
            ))}
          </ul>
        </Card>
      </Split>

      <CatalogueFooter />
    </>
  );
}
