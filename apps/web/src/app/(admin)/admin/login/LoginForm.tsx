"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { TextField, SubmitButton, inputClass } from "@/components/ui/FormFields";

type Errors = { email?: string; password?: string; code?: string };

export default function LoginForm() {
  const router = useRouter();
  const [errors, setErrors] = useState<Errors>({});
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);

  function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const data = Object.fromEntries(new FormData(e.currentTarget)) as Record<string, string>;

    const newErrors: Errors = {};
    if (!/^\S+@\S+\.\S+$/.test(data.email.trim())) newErrors.email = "Enter your work email.";
    if (!data.password) newErrors.password = "Enter your password.";
    if (!/^\d{6}$/.test(data.code.replace(/\s/g, ""))) newErrors.code = "Enter the 6-digit code from your authenticator app.";
    setErrors(newErrors);

    const firstError = Object.keys(newErrors)[0];
    if (firstError) {
      document.getElementById(firstError)?.focus();
      return;
    }

    // TODO: call POST /api/v1/admin/auth/login once the backend is ready
    setLoading(true);
    router.push("/admin");
  }

  return (
    <form
      noValidate
      onSubmit={handleSubmit}
      onChange={(e) => {
        const field = (e.target as { name?: string }).name as keyof Errors;
        if (errors[field]) setErrors({ ...errors, [field]: undefined });
      }}
      className="flex w-full max-w-[480px] flex-col gap-5 rounded-[28px] border border-[#e3eaf6] bg-white px-6 pt-9 pb-8 shadow-[0_16px_40px_rgba(11,31,58,0.1)] sm:px-10 sm:pt-11 sm:pb-10"
    >
      <div>
        <h1 className="font-display text-[26px] font-semibold text-ink sm:text-[30px]">Staff sign in</h1>
        <p className="mt-2 text-[15px] text-muted">Use your Needora work account to continue.</p>
      </div>

      <TextField label="Work email" name="email" type="email" autoComplete="username" placeholder="name@needora.pk" error={errors.email} />

      {/* password has a show/hide button, so it is built here instead of using TextField */}
      <div className="flex flex-col gap-1.5">
        <label htmlFor="password" className="text-[13px] font-medium text-ink">
          Password
        </label>
        <div className="relative">
          <input
            id="password"
            name="password"
            type={showPassword ? "text" : "password"}
            autoComplete="current-password"
            aria-invalid={errors.password ? true : undefined}
            aria-describedby={errors.password ? "password-error" : undefined}
            className={`${inputClass} pr-20 ${errors.password ? "border-[#d92d20] bg-white" : "border-line bg-[#f8fafd]"}`}
          />
          <button
            type="button"
            onClick={() => setShowPassword(!showPassword)}
            aria-pressed={showPassword}
            className="absolute top-1/2 right-2 -translate-y-1/2 rounded-lg px-3 py-2 text-[13px] font-semibold text-brand-ink hover:bg-brand-soft"
          >
            {showPassword ? "Hide" : "Show"}
          </button>
        </div>
        {errors.password && (
          <p id="password-error" className="text-[13px] text-[#d92d20]">
            {errors.password}
          </p>
        )}
      </div>

      <TextField
        label="Two-factor code"
        name="code"
        inputMode="numeric"
        autoComplete="one-time-code"
        maxLength={7}
        placeholder="6-digit code"
        error={errors.code}
      />

      <SubmitButton loading={loading} loadingText="Signing in...">
        Sign in
      </SubmitButton>

      <p className="flex items-start gap-2.5 rounded-xl bg-brand-soft px-3.5 py-3 text-[13px] leading-5 text-brand-ink">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true" className="mt-px shrink-0">
          <rect x="4" y="11" width="16" height="10" rx="2" />
          <path d="M8 11V7a4 4 0 0 1 8 0v4" />
        </svg>
        Two-factor sign-in is required for every staff account.
      </p>
    </form>
  );
}
