"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { SelectField, SubmitButton, TextArea, TextField } from "@/components/ui/FormFields";
import ComingSoonDialog from "@/components/ui/ComingSoonDialog";
import { contact } from "@/data/site";
import { apiReady, submitForm } from "@/lib/api";

const enquiryTopics = [
  "General question",
  "Help with a job",
  "Joining as a professional",
  "Business enquiry",
  "Feedback",
];

type Errors = Partial<Record<"name" | "email" | "topic" | "message", string>>;

export default function ContactForm({ initialTopic = "" }: { initialTopic?: string }) {
  const [errors, setErrors] = useState<Errors>({});
  const [loading, setLoading] = useState(false);
  const [failed, setFailed] = useState(false);
  const [sent, setSent] = useState(false);
  const [notLive, setNotLive] = useState(false);

  // close the popup with Escape
  useEffect(() => {
    if (!sent) return;
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && setSent(false);
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [sent]);

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = e.currentTarget;
    const data = Object.fromEntries(new FormData(form)) as Record<string, string>;

    const newErrors: Errors = {};
    if (data.name.trim().length < 3) newErrors.name = "Please enter your full name.";
    if (!/^\S+@\S+\.\S+$/.test(data.email.trim())) newErrors.email = "Please enter a valid email.";
    if (!data.topic) newErrors.topic = "Choose a topic.";
    if (data.message.trim().length < 10) newErrors.message = "Please write a little more (at least 10 characters).";
    setErrors(newErrors);
    const firstError = Object.keys(newErrors)[0];
    if (firstError) {
      form.querySelector<HTMLElement>(`[name="${firstError}"]`)?.focus();
      return;
    }

    // backend not connected yet: keep what they typed and explain instead of faking a success
    if (!apiReady) {
      setNotLive(true);
      return;
    }

    setLoading(true);
    setFailed(false);
    try {
      await submitForm("/api/v1/public/enquiries", data);
      form.reset();
      setSent(true);
    } catch {
      setFailed(true);
    } finally {
      setLoading(false);
    }
  }

  return (
    <>
      <form method="post"
        onSubmit={handleSubmit}
        onChange={(e) => {
          // hide a field's error as soon as they start fixing it
          const field = (e.target as { name?: string }).name as keyof Errors;
          if (errors[field]) setErrors({ ...errors, [field]: undefined });
        }}
        noValidate
        className="mx-auto flex max-w-[642px] flex-col gap-4 rounded-[20px] bg-white p-6 shadow-card md:p-9"
      >
        <div>
          <h2 className="font-display text-[22px] font-bold text-ink">Send an enquiry</h2>
          <p className="mt-2 text-sm text-muted">Fill in the form and our team will reply by email.</p>
        </div>
        <TextField label="Full name" name="name" placeholder="Your name" error={errors.name} />
        <TextField label="Email" name="email" type="email" placeholder="name@example.com" error={errors.email} />
        <SelectField
          label="Topic"
          name="topic"
          placeholder="Choose a topic"
          options={enquiryTopics}
          defaultValue={initialTopic}
          error={errors.topic}
        />
        <TextArea label="Message" name="message" placeholder="How can we help?" error={errors.message} />
        {failed && <p className="text-sm text-[#d92d20]">Something went wrong. Please try again.</p>}
        <SubmitButton loading={loading}>Send message</SubmitButton>
      </form>

      {sent && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-[#0b1f3a]/55 px-6"
          onClick={() => setSent(false)}
        >
          <div
            role="dialog"
            aria-modal="true"
            aria-labelledby="sent-title"
            className="w-full max-w-[420px] rounded-[20px] bg-white px-10 py-9 text-center shadow-card"
            onClick={(e) => e.stopPropagation()}
          >
            <span className="mx-auto flex size-[72px] items-center justify-center rounded-full bg-[#e8f7f0] text-[28px] font-bold text-[#019762]">
              ✓
            </span>
            <h2 id="sent-title" className="mt-4 font-display text-2xl font-bold text-ink">
              Message sent
            </h2>
            <p className="mt-3 text-sm text-muted">Thanks for contacting Needora. Our team will reply by email.</p>
            <Link
              href="/"
              className="mt-5 inline-block rounded-xl bg-brand-gradient px-7 py-3 text-sm font-semibold text-white"
            >
              Back to home
            </Link>
          </div>
        </div>
      )}

      <ComingSoonDialog
        open={notLive}
        onClose={() => setNotLive(false)}
        title="Online enquiries open at launch"
        text="Our message system goes live with the Needora launch. Until then, you can reach the team by email."
      >
        <a href={`mailto:${contact.email}`} className="font-semibold text-brand hover:underline">
          {contact.email}
        </a>
      </ComingSoonDialog>
    </>
  );
}
