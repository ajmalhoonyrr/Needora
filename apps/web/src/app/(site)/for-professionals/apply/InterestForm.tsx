"use client";

import Image from "next/image";
import { useEffect, useRef, useState } from "react";
import { SelectField, SubmitButton, TextField } from "@/components/ui/FormFields";
import { categories } from "@/data/categories";
import ComingSoonDialog from "@/components/ui/ComingSoonDialog";
import { contact } from "@/data/site";
import { apiReady, submitForm } from "@/lib/api";

const experienceOptions = ["Less than 1 year", "1 to 3 years", "3 to 5 years", "More than 5 years"];

type Errors = Partial<Record<"name" | "phone" | "city" | "trade" | "experience", string>>;

export default function InterestForm() {
  const [errors, setErrors] = useState<Errors>({});
  const [loading, setLoading] = useState(false);
  const [sent, setSent] = useState(false);
  const [notLive, setNotLive] = useState(false);
  const [failed, setFailed] = useState(false);
  const doneRef = useRef<HTMLDivElement>(null);

  // the form is replaced by a shorter card, so bring it into view (mainly for phones)
  useEffect(() => {
    if (sent) doneRef.current?.scrollIntoView({ behavior: "instant", block: "center" });
  }, [sent]);

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = e.currentTarget;
    const data = Object.fromEntries(new FormData(form)) as Record<string, string>;

    const newErrors: Errors = {};
    if (data.name.trim().length < 3) newErrors.name = "Please enter your full name.";
    if (!/^03\d{2}\s?\d{7}$/.test(data.phone.trim())) newErrors.phone = "Enter a mobile number like 0300 1234567.";
    if (!data.city.trim()) newErrors.city = "Please enter your city.";
    if (!data.trade) newErrors.trade = "Choose your main trade.";
    if (!data.experience) newErrors.experience = "Choose your experience.";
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
      await submitForm("/api/v1/public/pro-leads", data);
      setSent(true);
    } catch {
      setFailed(true);
    } finally {
      setLoading(false);
    }
  }

  if (sent) {
    return (
      <div
        ref={doneRef}
        role="status"
        className="mx-auto flex max-w-[642px] flex-col items-center gap-3 rounded-[20px] bg-[#e8f7f0] px-8 py-10 text-center"
      >
        <span className="flex size-16 items-center justify-center rounded-full bg-[#019762]">
          <Image src="/icons/check-large.svg" alt="" width={32} height={32} />
        </span>
        <h2 className="mt-2 font-display text-2xl font-bold text-ink">Thanks, we received your details</h2>
        <p className="max-w-[480px] text-[15px] leading-6 text-muted">
          Our team will review your interest and contact you using the number you gave.
        </p>
      </div>
    );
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
          <h2 className="font-display text-[22px] font-bold text-ink">Register your interest</h2>
          <p className="mt-2 text-sm text-muted">This is not an application. We will contact you to continue.</p>
        </div>
        <TextField label="Full name" name="name" placeholder="Your name" error={errors.name} />
        <TextField label="Mobile number" name="phone" type="tel" placeholder="03xx xxxxxxx" error={errors.phone} />
        <TextField label="City" name="city" placeholder="Sahiwal" defaultValue="Sahiwal" error={errors.city} />
        <SelectField
          label="Main trade"
          name="trade"
          placeholder="Choose a category"
          options={categories.map((c) => c.name)}
          error={errors.trade}
        />
        <SelectField
          label="Years of experience"
          name="experience"
          placeholder="Choose"
          options={experienceOptions}
          error={errors.experience}
        />
        {failed && <p className="text-sm text-[#d92d20]">Something went wrong. Please try again.</p>}
        <SubmitButton loading={loading}>Submit interest</SubmitButton>
      </form>

      <ComingSoonDialog
        open={notLive}
        onClose={() => setNotLive(false)}
        title="Professional sign-ups open at launch"
        text="We will start accepting professionals at launch. Until then, email us your name, trade and city and we will get in touch."
      >
        <a href={`mailto:${contact.email}`} className="font-semibold text-brand hover:underline">
          {contact.email}
        </a>
      </ComingSoonDialog>
    </>
  );
}
