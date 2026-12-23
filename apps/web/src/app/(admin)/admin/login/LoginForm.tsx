"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { TextField, SubmitButton } from "@/components/ui/FormFields";
import { api, ApiError, saveSession, type StaffUser } from "@/lib/admin-api";

type Errors = { phone?: string; code?: string; password?: string; form?: string };

export default function LoginForm() {
  const router = useRouter();
  const [errors, setErrors] = useState<Errors>({});
  const [codeSent, setCodeSent] = useState(false);
  const [loading, setLoading] = useState(false);
  // staff can sign in with a code by SMS or with their password
  const [usePassword, setUsePassword] = useState(false);

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const data = Object.fromEntries(new FormData(e.currentTarget)) as Record<string, string>;
    const phone = data.phone.replace(/[\s-]/g, "");

    const newErrors: Errors = {};
    if (!/^(\+92|0)3\d{9}$/.test(phone)) newErrors.phone = "Enter your work mobile number, e.g. 0300 1234567.";
    if (!usePassword && codeSent && !/^\d{4,6}$/.test((data.code ?? "").trim())) newErrors.code = "Enter the code sent to your phone.";
    if (usePassword && !data.password) newErrors.password = "Enter your password.";
    setErrors(newErrors);
    const firstError = Object.keys(newErrors)[0];
    if (firstError) {
      document.getElementById(firstError)?.focus();
      return;
    }

    setLoading(true);
    try {
      if (usePassword) {
        const res = await api<{ access_token: string; user: StaffUser }>("/auth/staff/password-login", {
          body: { phone, password: data.password },
        });
        saveSession(res.access_token, res.user);
        router.push("/admin");
      } else if (!codeSent) {
        await api("/auth/otp/request", { body: { phone } });
        setCodeSent(true);
      } else {
        const res = await api<{ access_token: string; user: StaffUser }>("/auth/staff/login", {
          body: { phone, code: data.code.trim() },
        });
        saveSession(res.access_token, res.user);
        router.push("/admin");
      }
    } catch (err) {
      setErrors({ form: err instanceof ApiError ? err.message : "Could not reach the server." });
    } finally {
      setLoading(false);
    }
  }

  return (
    <form method="post"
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

      <TextField
        label="Work mobile number"
        name="phone"
        type="tel"
        autoComplete="username"
        placeholder="03xx xxxxxxx"
        error={errors.phone}
      />

      {usePassword && (
        <TextField
          label="Password"
          name="password"
          type="password"
          autoComplete="current-password"
          placeholder="Your password"
          error={errors.password}
        />
      )}

      {!usePassword && codeSent && (
        <TextField
          label="Sign-in code"
          name="code"
          autoFocus
          inputMode="numeric"
          autoComplete="one-time-code"
          maxLength={6}
          placeholder="Code from SMS"
          error={errors.code}
        />
      )}

      {errors.form && (
        <p role="alert" className="rounded-xl bg-[#fef3f2] px-3.5 py-3 text-[13px] text-[#b42318]">
          {errors.form}
        </p>
      )}

      <SubmitButton loading={loading} loadingText={usePassword || codeSent ? "Signing in..." : "Sending code..."}>
        {usePassword || codeSent ? "Sign in" : "Send code"}
      </SubmitButton>

      <button
        type="button"
        onClick={() => {
          setUsePassword(!usePassword);
          setErrors({});
        }}
        className="-mt-2 self-center text-[14px] font-semibold text-brand hover:underline"
      >
        {usePassword ? "Use a code by SMS instead" : "Sign in with password instead"}
      </button>

      <p className="flex items-start gap-2.5 rounded-xl bg-brand-soft px-3.5 py-3 text-[13px] leading-5 text-brand-ink">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true" className="mt-px shrink-0">
          <rect x="4" y="11" width="16" height="10" rx="2" />
          <path d="M8 11V7a4 4 0 0 1 8 0v4" />
        </svg>
        Only staff accounts can sign in here, with a one-time code by SMS or your password.
      </p>
    </form>
  );
}
