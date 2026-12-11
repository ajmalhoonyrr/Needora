"use client";

import Link from "next/link";
import { useState, useSyncExternalStore } from "react";

const STORAGE_KEY = "needora-cookie-choices";
const POLICY_VERSION = "0.1";

type Choices = { analytics: boolean; marketing: boolean };

function Toggle({ on, locked, onChange, label }: { on: boolean; locked?: boolean; onChange?: () => void; label: string }) {
  return (
    <button
      type="button"
      role="switch"
      aria-checked={on}
      aria-label={label}
      disabled={locked}
      onClick={onChange}
      className={`relative h-6 w-11 shrink-0 rounded-full transition before:absolute before:-inset-2.5 ${on ? "bg-brand" : "bg-[#dfe6f1]"} ${
        locked ? "cursor-not-allowed" : "cursor-pointer"
      }`}
    >
      <span
        className={`absolute top-1 size-4 rounded-full bg-white shadow transition-all ${on ? "left-6" : "left-1"}`}
      />
    </button>
  );
}

function readStored(value: string | null): Choices {
  const none = { analytics: false, marketing: false };
  if (!value) return none;
  // a broken value in storage shouldn't take the whole page down
  try {
    const parsed = JSON.parse(value);
    return { analytics: !!parsed.analytics, marketing: !!parsed.marketing };
  } catch {
    return none;
  }
}

export default function CookieChoices() {
  // earlier choices saved in this browser (null on the server)
  const stored = useSyncExternalStore(
    () => () => {},
    () => localStorage.getItem(STORAGE_KEY),
    () => null,
  );
  const [edited, setChoices] = useState<Choices | null>(null);
  const [saved, setSaved] = useState(false);

  const choices = edited ?? readStored(stored);

  function save(next: Choices) {
    setChoices(next);
    localStorage.setItem(
      STORAGE_KEY,
      JSON.stringify({ ...next, essential: true, version: POLICY_VERSION, savedAt: new Date().toISOString() }),
    );
    setSaved(true);
  }

  const rows = [
    {
      key: "essential",
      title: "Strictly necessary",
      text: "Needed for the site to work. Always on.",
    },
    { key: "analytics", title: "Analytics", text: "Helps us understand how the site is used." },
    { key: "marketing", title: "Marketing", text: "Used to show relevant content." },
  ] as const;

  return (
    <div className="mx-auto flex max-w-[760px] flex-col items-center gap-6">
      <div className="w-full overflow-hidden rounded-[20px] border border-line bg-white shadow-card">
        {rows.map((row, i) => (
          <div key={row.key} className={`flex items-center justify-between gap-6 px-6 py-5 ${i > 0 ? "border-t border-line" : ""}`}>
            <div>
              <p className="font-display text-base font-semibold text-ink">{row.title}</p>
              <p className="mt-1 text-sm text-muted">{row.text}</p>
            </div>
            {row.key === "essential" ? (
              <Toggle on locked label={row.title} />
            ) : (
              <Toggle
                on={choices[row.key]}
                label={row.title}
                onChange={() => setChoices({ ...choices, [row.key]: !choices[row.key] })}
              />
            )}
          </div>
        ))}
      </div>

      {saved && (
        <p className="rounded-xl bg-[#e8f7f0] px-5 py-3 text-center text-sm font-medium text-[#067647]" role="status">
          Your choices have been saved.{" "}
          <Link href="/" className="font-semibold underline">
            Back to home
          </Link>
        </p>
      )}

      <div className="flex flex-wrap justify-center gap-3">
          <button
            type="button"
            onClick={() => save({ analytics: true, marketing: true })}
            className="rounded-xl bg-brand-gradient px-6 py-3.5 text-[15px] font-semibold text-white shadow-card"
          >
            Accept all
          </button>
          <button
            type="button"
            onClick={() => save(choices)}
            className="rounded-xl border border-[#d5deef] bg-white px-6 py-3.5 text-[15px] font-semibold text-ink hover:border-brand"
          >
            Save choices
          </button>
          <button
            type="button"
            onClick={() => save({ analytics: false, marketing: false })}
            className="rounded-xl border border-[#d5deef] bg-white px-6 py-3.5 text-[15px] font-semibold text-ink hover:border-brand"
          >
            Reject non-essential
          </button>
      </div>

      <p className="text-center text-sm text-muted">
        You can change these at any time from this page. Read our{" "}
        <Link href="/legal/privacy" className="font-semibold text-brand-ink hover:underline">
          Privacy Policy
        </Link>{" "}
        to learn more.
      </p>
    </div>
  );
}
