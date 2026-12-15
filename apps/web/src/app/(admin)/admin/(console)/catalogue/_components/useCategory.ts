"use client";

import { useParams } from "next/navigation";
import { useAdminData } from "@/lib/admin-api";
import type { ApiCategory } from "@/data/admin-catalogue";

// All categories, refreshed when someone changes the catalogue.
export function useCategories() {
  return useAdminData<{ items: ApiCategory[] }>("/admin/categories", ["catalogue."]);
}

// The category of the current /admin/catalogue/[slug] page.
export function useCategory() {
  const { slug } = useParams<{ slug: string }>();
  const result = useCategories();
  const category = result.data?.items.find((c) => c.slug === slug);
  return { ...result, slug, category };
}
