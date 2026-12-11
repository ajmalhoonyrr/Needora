// Shown while an admin screen loads (A-03 loading state, used for every screen).
export default function AdminLoading() {
  return (
    <div aria-busy="true" aria-label="Loading" className="animate-pulse">
      <div className="mb-6">
        <div className="h-7 w-56 rounded-lg bg-[#e3eaf6]" />
        <div className="mt-2.5 h-4 w-40 rounded-md bg-[#eaf0f8]" />
      </div>
      <div className="mb-4 h-11 rounded-xl bg-[#eaf0f8]" />
      <div className="rounded-[18px] border border-line bg-white p-[18px]">
        <div className="mb-4 h-9 rounded-[10px] bg-canvas" />
        <div className="flex flex-col gap-3">
          {Array.from({ length: 7 }, (_, i) => (
            <div key={i} className="h-10 rounded-xl bg-[#eef2fa]" />
          ))}
        </div>
      </div>
    </div>
  );
}
