import type { Metadata } from "next";

// staff-only area, keep it out of search results
export const metadata: Metadata = {
  title: "Needora Admin",
  robots: { index: false, follow: false },
};

export default function AdminRootLayout({ children }: { children: React.ReactNode }) {
  return <div className="flex flex-1 flex-col bg-canvas">{children}</div>;
}
