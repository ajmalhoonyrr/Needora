import { notFound } from "next/navigation";
import { adminCategories, getAdminCategory, pricingRules } from "@/data/admin-catalogue";
import PricingEditor from "../../_components/PricingEditor";

export const instant = false;

export function generateStaticParams() {
  return adminCategories.map((c) => ({ slug: c.slug }));
}

// A-26 Service type & pricing rule editor
export default async function ServicesEditorPage(props: PageProps<"/admin/catalogue/[slug]/services">) {
  const { slug } = await props.params;
  const category = getAdminCategory(slug);
  if (!category) notFound();

  return <PricingEditor slug={slug} rule={pricingRules[slug]} />;
}
