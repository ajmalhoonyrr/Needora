import type { Metadata } from "next";
import PageHero from "@/components/sections/PageHero";
import IconCards from "@/components/sections/IconCards";
import StoreBadges from "@/components/ui/StoreBadges";
import AppShowcase from "@/components/sections/AppShowcase";

export const metadata: Metadata = {
  description: "Download the Needora app to request services, chat and track jobs.",
  alternates: { canonical: "/download" },
};

// rough QR look for the preview; the real code goes here once the store pages exist
const qrSize = 13;
function isFinder(r: number, c: number) {
  return (r < 4 && c < 4) || (r < 4 && c > qrSize - 5) || (r > qrSize - 5 && c < 4);
}
const qrCells = Array.from({ length: qrSize * qrSize }, (_, i) => {
  const r = Math.floor(i / qrSize);
  const c = i % qrSize;
  if (isFinder(r, c)) return false;
  return (r * 7 + c * 11 + r * c) % 5 < 2;
});

function QrPreview() {
  return (
    <div className="relative size-[168px] shrink-0 overflow-hidden rounded-3xl border border-line bg-white p-4 shadow-card">
      <div className="relative grid size-full grid-cols-13 gap-[2px] opacity-30 blur-[1.5px]" aria-hidden="true">
        {qrCells.map((filled, i) => (
          <span key={i} className={filled ? "rounded-[2px] bg-ink" : ""} />
        ))}
        {/* the three corner squares */}
        <span className="absolute top-0 left-0 size-[29%] rounded-md border-[5px] border-ink" />
        <span className="absolute top-0 right-0 size-[29%] rounded-md border-[5px] border-ink" />
        <span className="absolute bottom-0 left-0 size-[29%] rounded-md border-[5px] border-ink" />
      </div>
      <span className="absolute inset-0 flex items-center justify-center">
        <span className="rounded-full bg-white px-3.5 py-1.5 text-xs font-bold tracking-wide text-brand uppercase shadow-[0_4px_12px_rgba(10,31,64,0.15)] ring-1 ring-line">
          Coming soon
        </span>
      </span>
    </div>
  );
}

export default function DownloadPage() {
  return (
    <>
      <PageHero
        badge="Launching soon on mobile"
        title="Get the Needora app"
        text="Request services, chat with professionals and track every job from your phone. The app is launching soon on iOS and Android."
        visual={<AppShowcase />}
      >
        <StoreBadges />
      </PageHero>

      <section id="scan" className="scroll-mt-24 py-14 md:py-[72px]">
        <div className="wrap">
          <div className="mx-auto flex max-w-[760px] flex-col items-center gap-8 rounded-[28px] border border-line bg-canvas p-8 sm:flex-row sm:p-10">
            <QrPreview />
            <div className="flex flex-col gap-3 text-center sm:text-left">
              <h2 className="font-display text-2xl font-bold text-ink">Scan to download</h2>
              <p className="text-[15px] leading-6 text-muted">
                Once the app is live, scan this code with your phone camera to open the right store page for your device.
              </p>
              <div className="mt-2 flex flex-wrap justify-center gap-3 sm:justify-start">
                <StoreBadges />
              </div>
            </div>
          </div>
        </div>
      </section>

      <IconCards
        canvas
        title="Open in the app"
        subtitle="Shared links open the right screen when the app is installed."
        items={[
          { icon: "/icons/home-blue.svg", title: "Job link", text: "Opens a job in the app." },
          { icon: "/icons/wallet.svg", title: "Quote link", text: "Opens a quote to review." },
          { icon: "/icons/user.svg", title: "Invite link", text: "Joins you to a referral or invitation." },
        ]}
      />
    </>
  );
}
