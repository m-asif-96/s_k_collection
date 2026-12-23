import { discountPercent } from "./format";
import type { Category, Product } from "./types";

export type Collection = {
  slug: string;
  title: string;
  description: string;
  image: string | null;
  products: Product[];
  /** Virtual collections span categories, so the category filter is useful there. */
  showCategoryFilter: boolean;
};

const VIRTUAL: Record<string, { title: string; description: string; pick: (p: Product) => boolean }> = {
  all: { title: "Shop All", description: "The complete S&K wardrobe — lawn, pret, formals, festive and modest wear.", pick: () => true },
  "new-arrivals": { title: "New Arrivals", description: "Fresh from the atelier. The latest drops, added every week.", pick: (p) => p.isNewArrival },
  bestsellers: { title: "Bestsellers", description: "The pieces our customers keep coming back for.", pick: (p) => p.isFeatured },
  sale: { title: "Sale", description: "Selected styles at special prices — while sizes last.", pick: (p) => discountPercent(p.price, p.salePrice) > 0 },
};

export const collectionSlugs = (categories: Category[]) => [...Object.keys(VIRTUAL), ...categories.map((c) => c.slug)];

export function resolveCollection(slug: string, categories: Category[], products: Product[]): Collection | null {
  const v = VIRTUAL[slug];
  if (v) {
    return { slug, title: v.title, description: v.description, image: null, products: products.filter(v.pick), showCategoryFilter: true };
  }
  const cat = categories.find((c) => c.slug === slug);
  if (!cat) return null;
  // Include sub-categories (Flutter admin supports parent_id).
  const ids = new Set([cat.id, ...categories.filter((c) => c.parentId === cat.id).map((c) => c.id)]);
  return {
    slug,
    title: cat.name,
    description: cat.description,
    image: cat.image,
    products: products.filter((p) => ids.has(p.categoryId) || p.categorySlug === slug),
    showCategoryFilter: ids.size > 1,
  };
}
