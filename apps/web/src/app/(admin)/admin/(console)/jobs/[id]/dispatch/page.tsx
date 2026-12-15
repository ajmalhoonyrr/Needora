"use client";

import { useParams } from "next/navigation";
import { InfoNote } from "@/components/admin/ui";
import { useAdminData } from "@/lib/admin-api";
import { eventActivity, type JobDetail } from "@/data/admin-jobs";
import RecordsRow from "../../_components/RecordsRow";
import AdminLoading from "../../../loading";
import DispatchBoard from "./DispatchBoard";

// A-36 Manual dispatch & reassignment (AM-04 opens from the Assign button)
export default function DispatchPage() {
  const { id } = useParams<{ id: string }>();
  const { data: job, error, loading } = useAdminData<JobDetail>(`/admin/jobs/${id}`, ["job."]);

  if (loading) return <AdminLoading />;
  if (!job) return <InfoNote tone="red">{error?.message}</InfoNote>;

  return (
    <>
      <DispatchBoard job={job} />
      <RecordsRow
        activity={eventActivity(job.events)}
        related={[
          { title: "Customer", text: "Open the customer profile", meta: "View", href: `/admin/customers/${job.customer.id}` },
          {
            title: "Professional",
            text: "Open the professional profile",
            meta: "View",
            href: job.professional ? `/admin/professionals/${job.professional.id}` : "/admin/professionals",
          },
          { title: "AI analysis", text: "Open the request analysis", meta: "View", href: "/admin/ai" },
          { title: "Payment", text: "Open the transaction", meta: "Open", href: job.payment ? `/admin/payments/${job.payment.id}` : "/admin/payments" },
        ]}
      />
    </>
  );
}
