import { notFound } from "next/navigation";
import { adminCategories, getAdminCategory } from "@/data/admin-catalogue";
import CategoryEditor from "../_components/CategoryEditor";

// demo slugs are known ahead of time
export const instant = false;

export function generateStaticParams() {
  return adminCategories.map((c) => ({ slug: c.slug }));
}

// A-25 Category & subcategory editor
export default async function CategoryEditorPage(props: PageProps<"/admin/catalogue/[slug]">) {
  const { slug } = await props.params;
  const category = getAdminCategory(slug);
  if (!category) notFound();

  return <CategoryEditor category={category} />;
}
