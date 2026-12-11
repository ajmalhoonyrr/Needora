"use client";

import { useState } from "react";
import { PageHeader, ButtonLink, Card, Pill, InfoNote, Split, buttonClass } from "@/components/admin/ui";
import AdminIcon from "@/components/admin/AdminIcon";
import { tones } from "@/data/admin";
import { recentInvites, staffStatusTone } from "@/data/admin-staff";
import { InviteForm } from "../_components/InviteForm";
import BottomCards from "../_components/BottomCards";

// A-51 Staff Invitation & Account Lifecycle
export default function InviteStaffPage() {
  const [sentTo, setSentTo] = useState("");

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
            <InfoNote>Invitees get a link to set up two-factor sign-in.</InfoNote>
            <Card title="Recent">
              <ul className="flex flex-col gap-2.5">
                {recentInvites.map((m) => (
                  <li key={m.email} className="flex items-center gap-3 rounded-2xl bg-canvas p-3">
                    <span className={`flex size-9 shrink-0 items-center justify-center rounded-xl ${tones[staffStatusTone[m.status]].icon}`}>
                      <AdminIcon name="users" className="size-4" />
                    </span>
                    <span className="min-w-0 flex-1">
                      <span className="block text-[13.5px] font-semibold text-ink">{m.name}</span>
                      <span className="block text-[12.5px] text-muted">{m.role}</span>
                    </span>
                    <Pill tone={staffStatusTone[m.status]}>{m.status}</Pill>
                  </li>
                ))}
              </ul>
            </Card>
          </>
        }
      >
        <Card title="Invitation">
          {sentTo && (
            <div className="mb-4">
              <InfoNote tone="green">Invitation sent to {sentTo}.</InfoNote>
            </div>
          )}
          <InviteForm id="invite-page-form" withName defaultRole="Support" onSent={setSentTo} />
        </Card>
      </Split>

      <BottomCards />
    </>
  );
}
