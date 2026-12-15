"use client";

import { useState } from "react";
import { PageHeader, ButtonLink, Card, Pill, InfoNote, Split, buttonClass } from "@/components/admin/ui";
import AdminIcon from "@/components/admin/AdminIcon";
import { tones } from "@/data/admin";
import { label, useAdminData } from "@/lib/admin-api";
import { staffRole, staffStatusTone, type ApiStaff } from "@/data/admin-staff";
import { InviteForm } from "../_components/InviteForm";
import BottomCards from "../_components/BottomCards";

// A-51 Staff Invitation & Account Lifecycle
export default function InviteStaffPage() {
  const [sentTo, setSentTo] = useState("");
  const staff = useAdminData<{ items: ApiStaff[] }>("/admin/staff", ["account."]);
  // newest staff first
  const recent = [...(staff.data?.items ?? [])].sort((a, b) => b.created_at.localeCompare(a.created_at)).slice(0, 3);

  return (
    <>
      <PageHeader
        title="Invite Staff"
        text="Add a new team member"
        back={{ href: "/admin/staff", label: "Staff, Roles & Audit" }}
        actions={
          <>
            <ButtonLink href="/admin/staff">Cancel</ButtonLink>
            {/* sits outside the form, so it points at it with the form attribute */}
            <button type="submit" form="invite-page-form" className={buttonClass("primary")}>
              <AdminIcon name="megaphone" className="size-4" />
              Send invite
            </button>
          </>
        }
      />

      <Split
        side={
          <>
            <InfoNote>New staff sign in with their phone number and a one-time code.</InfoNote>
            <Card title="Recent">
              <ul className="flex flex-col gap-2.5">
                {recent.length === 0 && <li className="text-[13.5px] text-muted">{staff.loading ? "Loading..." : "No staff yet."}</li>}
                {recent.map((m) => {
                  const status = label(m.account_status);
                  const tone = staffStatusTone[status] ?? "blue";
                  return (
                    <li key={m.id} className="flex items-center gap-3 rounded-2xl bg-canvas p-3">
                      <span className={`flex size-9 shrink-0 items-center justify-center rounded-xl ${tones[tone].icon}`}>
                        <AdminIcon name="users" className="size-4" />
                      </span>
                      <span className="min-w-0 flex-1">
                        <span className="block text-[13.5px] font-semibold text-ink">{m.full_name ?? m.phone}</span>
                        <span className="block text-[12.5px] text-muted">{staffRole(m)}</span>
                      </span>
                      <Pill tone={tone}>{status}</Pill>
                    </li>
                  );
                })}
              </ul>
            </Card>
          </>
        }
      >
        <Card title="Invitation">
          {sentTo && (
            <div className="mb-4">
              <InfoNote tone="green">{sentTo} added to staff.</InfoNote>
            </div>
          )}
          <InviteForm
            id="invite-page-form"
            defaultRole="Support"
            onSent={(name) => {
              setSentTo(name);
              staff.reload();
            }}
          />
        </Card>
      </Split>

      <BottomCards />
    </>
  );
}
