import type { MetadataRoute } from "next";
import { categories } from "@/data/categories";
import { articles } from "@/data/help";
import { legalDocs } from "@/data/legal";

const SITE_URL = process.env.NEXT_PUBLIC_SITE_URL ?? "https://needora.pk";

const pages = [
  "",
  "/how-it-works",
  "/services",
  "/for-professionals",
  "/for-professionals/apply",
  "/for-businesses",
  "/trust-and-safety",
  "/help",
  "/about",
  "/contact",
  "/download",
  "/cookies",
];

export default function sitemap(): MetadataRoute.Sitemap {
  return [
    ...pages,
    ...categories.map((c) => `/services/${c.slug}`),
    ...articles.map((a) => `/help/${a.slug}`),
    ...legalDocs.map((d) => `/legal/${d.slug}`),
  ].map((path) => ({ url: `${SITE_URL}${path}` }));
}
