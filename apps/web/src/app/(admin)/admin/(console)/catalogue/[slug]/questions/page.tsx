import { notFound } from "next/navigation";
import { adminCategories, getAdminCategory, questionTemplates } from "@/data/admin-catalogue";
import QuestionTable from "../../_components/QuestionTable";

export const instant = false;

export function generateStaticParams() {
  return adminCategories.map((c) => ({ slug: c.slug }));
}

// A-29 Question template builder
export default async function QuestionsEditorPage(props: PageProps<"/admin/catalogue/[slug]/questions">) {
  const { slug } = await props.params;
  const category = getAdminCategory(slug);
  if (!category) notFound();

  return <QuestionTable slug={slug} categoryName={category.name} initial={questionTemplates[slug]} />;
}
