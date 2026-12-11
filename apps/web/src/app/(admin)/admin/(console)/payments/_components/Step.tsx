// one step of a timeline: done (green tick), current (blue ring) or waiting (grey)
export default function Step({ title, time, state }: { title: string; time?: string; state: "done" | "current" | "waiting" }) {
  return (
    <li className="flex items-start gap-3">
      {state === "done" && (
        <span className="flex size-6 shrink-0 items-center justify-center rounded-full bg-[#019762] text-white">
          <svg viewBox="0 0 24 24" className="size-3.5" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
            <path d="m5 12 5 5L20 7" />
          </svg>
        </span>
      )}
      {state === "current" && (
        <span className="flex size-6 shrink-0 items-center justify-center rounded-full border-2 border-brand">
          <span className="size-2.5 rounded-full bg-brand" />
        </span>
      )}
      {state === "waiting" && <span className="size-6 shrink-0 rounded-full bg-[#eef2f8]" />}
      <div>
        <p className={`text-[13.5px] font-semibold ${state === "waiting" ? "text-muted" : "text-ink"}`}>{title}</p>
        {time && <p className="text-[12px] text-muted">{time}</p>}
        <span className="sr-only">{state === "done" ? "Done" : state === "current" ? "In progress" : "Not started"}</span>
      </div>
    </li>
  );
}
