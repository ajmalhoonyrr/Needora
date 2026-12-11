import { notFound } from "next/navigation";
import { PageHeader, Card, Pill, KeyValues, ActivityList, Split } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { verificationCases, getCase, proActivity, proRelated } from "@/data/admin-pros";

// demo ids are known ahead of time
export const instant = false;

export function generateStaticParams() {
  return verificationCases.map((c) => ({ id: c.id }));
}

// A-23 Verification decision & four-eyes approval
export default async function DecisionPage(props: PageProps<"/admin/verification/[id]/decision">) {
  const { id } = await props.params;
  const item = getCase(id);
  if (!item) notFound();

  return (
    <>
      <PageHeader
        title="Verification Decision"
        text="Second reviewer must approve"
        back={{ href: `/admin/verification/${item.id}`, label: "Evidence Viewer" }}
        actions={
          <>
            <ConfirmAction label="Request more info" title={`Ask ${item.applicant} for more info`} done="Info request sent" />
            <ConfirmAction label="Reject" variant="danger" title={`Reject ${item.applicant}`} done="Application rejected" />
            <ConfirmAction
              label="Approve"
              variant="primary"
              title={`Approve ${item.applicant}`}
              text="Your approval is the second review. The account goes live once you confirm. A reason is required."
              done="Application approved"
            />
          </>
        }
      />

      <div className="mb-4">
        <Split
          side={
            <Card title="Four-eyes flow">
              <ol className="flex flex-col">
                {item.flow.map((s) => (
                  <li key={s.step} className="flex items-center gap-3 border-b border-[#eef2f8] py-3 last:border-0">
                    <span className={`size-2.5 shrink-0 rounded-full ${s.done ? "bg-[#019762]" : "bg-[#cfd8e6]"}`} />
                    <span className="flex-1 text-[13.5px] font-medium text-ink">{s.step}</span>
                    <span className="text-[12.5px] text-muted">{s.when}</span>
                  </li>
                ))}
              </ol>
            </Card>
          }
        >
          <Card title="Application">
            <KeyValues
              items={[
                { label: "Applicant", value: item.applicant },
                { label: "Category", value: item.category },
                {
                  label: "Reviewer 1",
                  value: (
                    <span className="inline-flex items-center gap-2">
                      {item.reviewer1.name}
                      <Pill tone={item.reviewer1.vote === "Approve" ? "green" : "blue"}>{item.reviewer1.vote}</Pill>
                    </span>
                  ),
                },
                { label: "Reviewer 2", value: <Pill tone="amber">{item.reviewer2}</Pill> },
              ]}
            />
          </Card>
        </Split>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={proActivity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={proRelated} />
        </Card>
      </div>
    </>
  );
}
