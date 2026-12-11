import type { Metadata } from "next";
import { Inter, Poppins } from "next/font/google";
import "./globals.css";

const inter = Inter({
  variable: "--font-inter",
  subsets: ["latin"],
});

const poppins = Poppins({
  variable: "--font-poppins",
  subsets: ["latin"],
  weight: ["500", "600", "700"],
});

const siteUrl = process.env.NEXT_PUBLIC_SITE_URL ?? "https://needora.pk";

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl),
  // same tab title on every page, pages only set description and canonical
  title: "Needora",
  description:
    "Describe the problem, get matched with a verified professional, and follow the job from your phone.",
  icons: { icon: "/images/logo-mark.png", apple: "/images/logo-mark.png" },
  openGraph: {
    type: "website",
    siteName: "Needora",
    locale: "en_PK",
  },
  twitter: { card: "summary_large_image" },
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en" data-scroll-behavior="smooth" className={`${inter.variable} ${poppins.variable} antialiased`}>
      <body className="flex min-h-screen flex-col font-sans">{children}</body>
    </html>
  );
}
