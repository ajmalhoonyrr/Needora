"use client";

import { useParams } from "next/navigation";
import { PageHeader, Card, KeyValues, Pill, Split, EmptyState, buttonClass } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { api, label, useAdminData } from "@/lib/admin-api";
import { templateStatus, templateStatusTone, type Template } from "@/data/admin-content";
import SectionFooter from "../../_components/SectionFooter";
import LoadNote from "../../../staff/_components/LoadNote";
import TemplateForm from "./TemplateForm";

// A-47 Notification template editor ([id] is the template key, e.g. quote_sent)
export default function TemplatePage() {
  const { id } = useParams<{ id: string }>();
  const { data, loading, error, reload } = useAdminData<{ items: Template[] }>("/admin/templates");
  const template = data?.items.find((t) => t.key === id);

  if (!template) {
    return (
      <Card>
        {data ? <EmptyState title="Template not found" text="Go back and pick a template from the list." /> : <LoadNote loading={loading} error={error} />}
      </Card>
    );
  }

  return (
    <>
      <PageHeader
        title={`Template: ${label(template.key)}`}
        text="Push notification"
        back={{ href: "/admin/content", label: "Notifications & Content" }}
        actions={
          <>
            {/* no test-send endpoint yet, see backend-gaps.md */}
            <ConfirmAction label="Send test" title="Send a test" text="Sends this template to your own device." done="Test sent to your device" onConfirm={() => api(`/admin/templates/${template.key}/test`, { body: {} })} />
            {/* submits the form below through the form attribute */}
            <button type="submit" form="template-form" className={buttonClass("primary")}>
              Save
            </button>
          </>
        }
      />

      <Split
        side={
          <Card title="Delivery">
            <KeyValues
              items={[
                { label: "Channel", value: "Push" },
                { label: "Trigger", value: label(template.key) },
                { label: "Status", value: <Pill tone={templateStatusTone[templateStatus(template)]}>{templateStatus(template)}</Pill> },
              ]}
            />
          </Card>
        }
      >
        <TemplateForm key={template.key} template={template} onSaved={reload} />
      </Split>

      <SectionFooter />
    </>
  );
}
