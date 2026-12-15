"use client";

import CategoryEditor from "../_components/CategoryEditor";
import CategoryLoading from "../_components/CategoryLoading";
import { useCategory } from "../_components/useCategory";

// A-25 Category & subcategory editor
export default function CategoryEditorPage() {
  const { category, data, loading, error, reload } = useCategory();
  if (!category) return <CategoryLoading loading={loading} error={error} />;

  const icons = [...new Set((data?.items ?? []).map((c) => c.icon_key).filter((k): k is string => Boolean(k)))];
  return <CategoryEditor key={category.id} category={category} iconOptions={icons} onSaved={reload} />;
}
