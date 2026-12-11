import PhoneShot from "@/components/ui/PhoneShot";
import FloatCard from "@/components/ui/FloatCard";

// Hero visual: two screens of the customer app with a few floating cards
// that sum up what Needora does.

export default function AppShowcase() {
  return (
    <div className="relative mx-auto h-[420px] w-full max-w-[480px] sm:h-[520px] lg:h-[clamp(460px,72svh,640px)] lg:max-w-none">
      {/* soft brand glow behind the phones */}
      <div className="absolute top-1/2 left-1/2 aspect-square w-[88%] -translate-x-1/2 -translate-y-1/2 rounded-full bg-[radial-gradient(circle,rgba(0,109,252,0.22)_0%,rgba(10,143,224,0.10)_45%,transparent_70%)]" />
      <div className="absolute top-[14%] left-1/2 aspect-square w-[62%] -translate-x-1/2 rounded-full border border-brand/10" />

      <PhoneShot
        src="/images/app/figma-tracking.png"
        alt="Needora app showing the professional on the way, arriving in 12 minutes"
        className="top-[9%] left-[6%] h-[84%] -rotate-[8deg] shadow-[0_30px_60px_-20px_rgba(10,31,64,0.45)] sm:left-[10%]"
      />
      <PhoneShot
        src="/images/app/figma-home.png"
        alt="Needora app home screen asking what needs fixing today"
        priority
        className="top-0 right-[6%] h-full shadow-[0_40px_80px_-24px_rgba(10,31,64,0.5)] sm:right-[10%]"
      />

      <FloatCard
        icon="check"
        tone="bg-[#16a34a]"
        title="Verified professional"
        text="ID and skills checked"
        className="top-[50%] left-0 motion-safe:animate-float sm:top-[16%]"
      />
      <FloatCard
        icon="clock"
        tone="bg-brand-gradient"
        title="Arriving in 12 min"
        text="Track the job live"
        className="bottom-[6%] left-0 motion-safe:animate-float [animation-delay:1.5s] sm:bottom-[12%] sm:left-[2%]"
      />
      <FloatCard
        icon="star"
        tone="bg-[#f59e0b]"
        title="Rate every job"
        text="Honest reviews only"
        className="right-0 bottom-[30%] hidden motion-safe:animate-float [animation-delay:3s] sm:flex"
      />
    </div>
  );
}
