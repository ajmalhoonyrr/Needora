import Image from "next/image";
import LoginForm from "./LoginForm";

const areas = ["Verification", "Live operations", "Payments", "Audit trail"];

// A-01 Staff login and two-factor
export default function AdminLoginPage() {
  return (
    <main className="flex min-h-screen flex-1">
      {/* brand side, only on large screens */}
      <section className="relative hidden w-1/2 overflow-hidden bg-[linear-gradient(137deg,#011c3c_0%,#004dbf_43%,#017cb6_71%)] p-[72px] text-white lg:flex lg:flex-col">
        <span aria-hidden="true" className="absolute -top-40 left-[300px] size-[520px] rounded-full bg-white/[0.06]" />
        <span aria-hidden="true" className="absolute -bottom-[60px] -left-[120px] size-[420px] rounded-full bg-white/[0.06]" />

        <div className="relative flex items-center gap-4">
          <Image src="/images/logo-mark.png" alt="" width={64} height={64} className="rounded-[18px]" priority />
          <span className="font-display text-[38px] font-bold">Needora</span>
        </div>

        <div className="relative my-auto max-w-[520px]">
          <p className="font-display text-[44px] leading-tight font-semibold xl:text-[48px]">Operations console</p>
          <p className="mt-5 text-lg leading-7 text-white/85">
            Verify professionals, run live jobs, resolve disputes and release payouts from one secure place.
          </p>
          <ul className="mt-6 flex flex-wrap gap-2.5">
            {areas.map((area) => (
              <li key={area} className="rounded-full bg-white/15 px-3.5 py-2 text-[13px] font-medium">
                {area}
              </li>
            ))}
          </ul>
        </div>

        <p className="relative text-[13px] font-medium text-white/70">Needora staff access only</p>
      </section>

      {/* sign in side */}
      <section className="flex flex-1 flex-col items-center justify-center px-5 py-12 sm:px-8">
        <div className="mb-8 flex items-center gap-2.5 lg:hidden">
          <Image src="/images/logo-mark.png" alt="" width={40} height={40} className="rounded-[11px]" />
          <span className="font-display text-2xl font-bold text-ink">Needora</span>
        </div>

        <LoginForm />

        <p className="mt-6 text-[13px] text-muted lg:hidden">Needora staff access only</p>
      </section>
    </main>
  );
}
