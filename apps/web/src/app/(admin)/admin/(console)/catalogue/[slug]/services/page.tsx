"use client";

import PricingEditor from "../../_components/PricingEditor";
import CategoryLoading from "../../_components/CategoryLoading";
import { useCategory } from "../../_components/useCategory";

// A-26 Service type & pricing rule editor
export default function ServicesEditorPage() {
  const { category, loading, error, reload } = useCategory();
  if (!category) return <CategoryLoading loading={loading} error={error} />;

  return <PricingEditor key={category.id} category={category} onSaved={reload} />;
}
