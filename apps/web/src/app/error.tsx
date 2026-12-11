"use client";

import Link from "next/link";
import StatusPage from "@/components/layout/StatusPage";

export default function ErrorPage({ reset }: { error: Error; reset: () => void }) {
  return (
    <StatusPage
      code="500"
      title="Something went wrong"
      text="We couldn't load this page. Please try again in a moment."
      action={
        <div className="flex gap-3">
          <button
            type="button"
            onClick={reset}
            className="rounded-xl border border-[#d5deef] bg-white px-6 py-3.5 text-[15px] font-semibold text-ink"
          >
            Try again
          </button>
          <Link href="/" className="rounded-xl bg-brand px-8 py-3.5 text-[15px] font-semibold text-white">
            Back to home
          </Link>
        </div>
      }
    />
  );
}
