import type { Metadata } from "next";
import { Suspense } from "react";
import { SearchResults } from "@/components/search/search-results";
import { getCategories, getProducts } from "@/lib/data";

export const metadata: Metadata = { title: "Search", robots: { index: false, follow: true } };

export default async function SearchPage() {
  const [products, categories] = await Promise.all([getProducts(), getCategories()]);
  return (
    <Suspense fallback={<div className="min-h-[60vh]" />}>
      <SearchResults products={products} categories={categories} />
    </Suspense>
  );
}
