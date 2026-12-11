import { notFound } from "next/navigation";
import { jobs, getJob, jobActivity } from "@/data/admin-jobs";
import RecordsRow from "../../_components/RecordsRow";
import DispatchBoard from "./DispatchBoard";

export const instant = false;

export function generateStaticParams() {
  return jobs.map((j) => ({ id: j.id }));
}

// A-36 Manual dispatch & reassignment (AM-04 opens from the Assign button)
export default async function DispatchPage(props: PageProps<"/admin/jobs/[id]/dispatch">) {
  const { id } = await props.params;
  const job = getJob(id);
  if (!job) notFound();

  return (
    <>
      <DispatchBoard jobId={job.id} />
      <RecordsRow
        activity={jobActivity}
        related={[
          { title: "Customer", text: "Open the customer profile", meta: "View", href: `/admin/customers/${job.customerId}` },
          { title: "Professional", text: "Open the professional profile", meta: "View", href: "/admin/professionals" },
          { title: "AI analysis", text: "Open the request analysis", meta: "View", href: "/admin/ai" },
          { title: "Payment", text: "Open the transaction", meta: "Open", href: "/admin/payments" },
        ]}
      />
    </>
  );
}
