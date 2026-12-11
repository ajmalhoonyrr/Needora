"use client";

import AdminIcon from "@/components/admin/AdminIcon";
import { buttonClass } from "@/components/admin/ui";

// A-03 error state, used by every admin screen. The sidebar stays usable.
export default function AdminError({ reset }: { error: Error; reset: () => void }) {
  return (
    <div className="flex flex-col items-center rounded-[18px] border border-line bg-white px-4 py-16 text-center">
      <span className="flex size-16 items-center justify-center rounded-full bg-[#fdecec] text-[#dc3b3b]">
        <AdminIcon name="alert" className="size-7" />
      </span>
      <h1 className="mt-4 font-display text-lg font-semibold text-ink">Couldn&apos;t load this page</h1>
      <p className="mt-1.5 max-w-sm text-[13.5px] text-muted">The server did not respond. Check the connection and try again.</p>
      <button type="button" onClick={reset} className={`mt-5 ${buttonClass("primary")}`}>
        Try again
      </button>
    </div>
  );
}
