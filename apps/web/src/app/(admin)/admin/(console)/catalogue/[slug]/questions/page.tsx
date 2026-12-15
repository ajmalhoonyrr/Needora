"use client";

import QuestionTable from "../../_components/QuestionTable";
import CategoryLoading from "../../_components/CategoryLoading";
import { useCategory } from "../../_components/useCategory";

// A-29 Question template builder
export default function QuestionsEditorPage() {
  const { category, loading, error } = useCategory();
  if (!category) return <CategoryLoading loading={loading} error={error} />;

  return <QuestionTable category={category} />;
}
