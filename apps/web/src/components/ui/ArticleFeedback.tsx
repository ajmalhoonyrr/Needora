"use client";

import Link from "next/link";
import { useState } from "react";

// Small "was this helpful" row under a help article.
// Only kept on the page for now; it gets sent to the API once that exists.
export default function ArticleFeedback() {
  const [answer, setAnswer] = useState<"yes" | "no" | null>(null);

  if (answer) {
    return (
      <p className="text-sm text-muted" role="status">
        {answer === "yes" ? (
          "Thanks for letting us know."
        ) : (
          <>
            Sorry about that.{" "}
            <Link href="/contact" className="font-semibold text-brand hover:underline">
              Tell our team what was missing
            </Link>
            .
          </>
        )}
      </p>
    );
  }

  return (
    <div className="flex flex-wrap items-center gap-3">
      <p className="text-sm font-semibold text-ink">Was this article helpful?</p>
      <div className="flex gap-2">
        {(["yes", "no"] as const).map((value) => (
          <button
            key={value}
            type="button"
            onClick={() => setAnswer(value)}
            className="h-9 rounded-full border border-line bg-white px-4 text-sm font-semibold text-ink transition-colors hover:border-brand hover:text-brand"
          >
            {value === "yes" ? "Yes" : "No"}
          </button>
        ))}
      </div>
    </div>
  );
}
