import Link from "next/link";

type Props = {
  code: string;
  title: string;
  text: string;
  action?: React.ReactNode;
};

// Used by the 404 and 500 pages. Kept minimal like the design: logo only, no footer.
export default function StatusPage({ code, title, text, action }: Props) {
  return (
    <div className="flex min-h-screen flex-col bg-gradient-to-b from-[#f4f8ff] to-[#dde9fd]">
      <header className="px-6 py-6 md:px-20">
        <Link href="/" className="font-display text-2xl font-bold text-ink">
          Needora
        </Link>
      </header>
      <main className="flex flex-1 items-center justify-center px-6 pb-20 text-center">
        <div className="flex max-w-[440px] flex-col items-center">
          <p className="font-display text-[110px] leading-[140px] font-bold text-[#c8dbfb] md:text-[150px] md:leading-[180px]">
            {code}
          </p>
          <h1 className="mt-2 font-display text-[32px] font-semibold text-ink">{title}</h1>
          <p className="mt-3 text-[15px] text-muted">{text}</p>
          <div className="mt-5">
            {action ?? (
              <Link href="/" className="inline-block rounded-xl bg-brand px-8 py-3.5 text-[15px] font-semibold text-white">
                Back to home
              </Link>
            )}
          </div>
        </div>
      </main>
    </div>
  );
}
