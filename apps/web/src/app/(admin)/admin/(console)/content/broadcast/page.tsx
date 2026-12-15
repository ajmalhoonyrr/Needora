"use client";

import { useState } from "react";
import { PageHeader, Card, KeyValues, InfoNote, Split, buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { SelectField, TextArea, TextField } from "@/components/ui/FormFields";
import { api, useAdminData, ApiError } from "@/lib/admin-api";
import { audienceRoles, audienceCodes } from "@/data/admin-content";
import type { ApiZone } from "@/data/admin-catalogue";
import SectionFooter from "../_components/SectionFooter";

type Errors = { title?: string; body?: string };

// A-48 Broadcast composer & audience preview
// The backend sends in-app + push to everyone with the role; city targeting and SMS/email are not there yet.
export default function BroadcastPage() {
  const [title, setTitle] = useState("");
  const [body, setBody] = useState("");
  const [channel, setChannel] = useState("Push");
  const [role, setRole] = useState(audienceRoles[0]);
  const [city, setCity] = useState("All cities");
  const [errors, setErrors] = useState<Errors>({});
  const [previewOpen, setPreviewOpen] = useState(false);
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [sending, setSending] = useState(false);
  const [sent, setSent] = useState("");
  const [failed, setFailed] = useState("");

  const counts = useAdminData<{ customers: number; professionals: number }>("/admin/dashboard", ["account."]).data;
  const zones = useAdminData<{ items: ApiZone[] }>("/admin/zones").data?.items ?? [];
  const cities = ["All cities", ...new Set(zones.map((z) => z.city))];
  const customers = counts?.customers ?? 0;
  const pros = counts?.professionals ?? 0;
  const reach = role === "Customers" ? customers : role === "Professionals" ? pros : customers + pros;

  // broadcasts always need a check and a confirmation before sending
  function sendNow() {
    const next: Errors = {};
    if (!title.trim()) next.title = "Enter a title.";
    if (body.trim().length < 10) next.body = "Write a message of at least 10 characters.";
    setErrors(next);
    if (Object.keys(next).length === 0) setConfirmOpen(true);
  }

  async function confirmSend() {
    setSending(true);
    setFailed("");
    try {
      const res = await api<{ sent_count: number }>("/admin/broadcasts", { body: { audience: audienceCodes[role], title: title.trim(), body: body.trim() } });
      setSent(`"${title}" sent to ${res.sent_count.toLocaleString("en-US")} people.`);
      setTitle("");
      setBody("");
    } catch (e) {
      setFailed(e instanceof ApiError ? e.message : "Could not send the broadcast.");
    } finally {
      setSending(false);
      setConfirmOpen(false);
    }
  }

  return (
    <>
      <PageHeader
        title="New Broadcast"
        text="Message to a selected audience"
        back={{ href: "/admin/content", label: "Notifications & Content" }}
        actions={
          <>
            <button type="button" onClick={() => setPreviewOpen(true)} className={buttonClass("ghost")}>
              Preview
            </button>
            <button type="button" onClick={sendNow} className={buttonClass("primary")}>
              Send now
            </button>
          </>
        }
      />

      {sent && (
        <div className="mb-4">
          <InfoNote tone="green">{sent}</InfoNote>
        </div>
      )}
      {failed && (
        <div className="mb-4">
          <InfoNote tone="red">{failed}</InfoNote>
        </div>
      )}

      <Split
        side={
          <Card title="Estimated reach">
            <p className="font-display text-[32px] leading-none font-bold text-ink">{reach.toLocaleString("en-US")}</p>
            <p className="mt-1.5 text-[12.5px] text-muted">
              {role} in {city}
            </p>
          </Card>
        }
      >
        <Card title="Message">
          <div className="flex flex-col gap-4">
            <TextField label="Title" name="title" value={title} error={errors.title} onChange={(e) => setTitle(e.target.value)} />
            <TextArea label="Body" name="body" rows={3} value={body} error={errors.body} onChange={(e) => setBody(e.target.value)} />
            <SelectField label="Channel" name="channel" placeholder="Choose channel" options={["Push"]} value={channel} onChange={(e) => setChannel(e.target.value || "Push")} />
          </div>
        </Card>

        <Card title="Audience">
          <div className="grid gap-4 sm:grid-cols-2">
            <SelectField label="Role" name="role" placeholder="Choose role" options={audienceRoles} value={role} onChange={(e) => setRole(e.target.value || audienceRoles[0])} />
            <SelectField label="City" name="city" placeholder="Choose city" options={cities} value={city} onChange={(e) => setCity(e.target.value || "All cities")} />
          </div>
        </Card>
      </Split>

      <SectionFooter />

      <Modal open={previewOpen} onClose={() => setPreviewOpen(false)} title="Preview" text={`How the ${channel.toLowerCase()} message looks on a phone.`}>
        <div className="rounded-2xl bg-[#0b1f3a] p-3">
          <div className="rounded-xl bg-white p-3">
            <p className="text-[11px] font-semibold text-muted uppercase">Needora · {channel}</p>
            <p className="mt-1 text-[13.5px] font-semibold break-words text-ink">{title || "No title"}</p>
            <p className="mt-0.5 text-[13px] break-words text-[#3a4a63]">{body || "No message"}</p>
          </div>
        </div>
      </Modal>

      <Modal open={confirmOpen} onClose={() => setConfirmOpen(false)} title="Send broadcast?" text="Sent messages cannot be called back.">
        <KeyValues
          items={[
            { label: "Title", value: title },
            { label: "Channel", value: channel },
            { label: "Audience", value: `${role} · ${city}` },
            { label: "Recipients", value: reach.toLocaleString("en-US") },
          ]}
        />
        <div className="mt-5 flex justify-end gap-2.5">
          <button type="button" onClick={() => setConfirmOpen(false)} className={buttonClass("ghost")}>
            Cancel
          </button>
          <button type="button" onClick={confirmSend} disabled={sending} className={buttonClass("primary")}>
            Send now
          </button>
        </div>
      </Modal>
    </>
  );
}
