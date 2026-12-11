import { notFound } from "next/navigation";
import { PageHeader, Card, KeyValues, Pill, Split, buttonClass } from "@/components/admin/ui";
import { ToastButton } from "@/components/admin/interactive";
import { templates, getTemplate, templateStatusTone } from "@/data/admin-content";
import SectionFooter from "../../_components/SectionFooter";
import TemplateForm from "./TemplateForm";

// demo ids are known ahead of time
export const instant = false;

export function generateStaticParams() {
  return templates.map((t) => ({ id: t.id }));
}

// A-47 Notification template editor
export default async function TemplatePage(props: PageProps<"/admin/content/templates/[id]">) {
  const { id } = await props.params;
  const template = getTemplate(id);
  if (!template) notFound();

  return (
    <>
      <PageHeader
        title={`Template: ${template.name}`}
        text={template.channel === "Push" ? "Push notification" : `${template.channel} notification`}
        back={{ href: "/admin/content", label: "Notifications & Content" }}
        actions={
          <>
            <ToastButton label="Send test" message="Test sent to your device" />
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
                { label: "Channel", value: template.channel },
                { label: "Trigger", value: template.name },
                { label: "Status", value: <Pill tone={templateStatusTone[template.status]}>{template.status}</Pill> },
              ]}
            />
          </Card>
        }
      >
        <TemplateForm template={template} />
      </Split>

      <SectionFooter />
    </>
  );
}
