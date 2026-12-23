"use client";

import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { searchProducts } from "@/lib/search";
import type { Category, Product } from "@/lib/types";
import { CollectionBrowser } from "../collection/browser";
import { ProductCard } from "../product-card";
import { SearchIcon } from "../icons";

type Props = { products: Product[]; categories: Category[] };

export function SearchResults({ products, categories }: Props) {
  const params = useSearchParams();
  const router = useRouter();
  const q = params.get("q")?.trim() ?? "";
  const results = q ? searchProducts(products, q) : [];

  return (
    <>
      <section className="mx-auto max-w-[1600px] px-4 pt-12 pb-8 text-center lg:px-10 lg:pt-16">
        <p className="eyebrow text-stone">Search</p>
        <form
          role="search"
          className="mx-auto mt-6 flex max-w-2xl items-center border-b border-ink pb-3"
          onSubmit={(e) => {
            e.preventDefault();
            const v = new FormData(e.currentTarget).get("q")?.toString().trim();
            router.replace(v ? `/search?q=${encodeURIComponent(v)}` : "/search");
          }}
        >
          <label htmlFor="search-page-q" className="sr-only">Search products</label>
          <input key={q} id="search-page-q" name="q" defaultValue={q} placeholder="Search lawn, velvet, abaya…" className="w-full bg-transparent text-center font-serif text-3xl outline-none placeholder:text-stone/50 md:text-5xl" />
          <button aria-label="Search"><SearchIcon width={26} height={26} /></button>
        </form>
        {q && (
          <p className="mt-6 text-stone" aria-live="polite">
            {results.length ? `${results.length} ${results.length === 1 ? "result" : "results"} for “${q}”` : `No results for “${q}”`}
          </p>
        )}
      </section>

      {results.length > 0 ? (
        // key resets filters when the search term changes
        <CollectionBrowser key={q} products={results} categories={categories} query={params} />
      ) : (
        <section className="mx-auto max-w-[1600px] px-4 pb-24 lg:px-10">
          <div className="mb-14 flex flex-wrap justify-center gap-2">
            {categories.map((c) => (
              <Link key={c.id} href={`/collections/${c.slug}`} className="border border-line px-4 py-2 text-sm transition-colors hover:border-ink">{c.name}</Link>
            ))}
          </div>
          <h2 className="mb-10 text-center font-serif text-3xl md:text-4xl">{q ? "You might like" : "Trending now"}</h2>
          <div className="grid grid-cols-2 gap-x-3 gap-y-10 lg:grid-cols-4 lg:gap-x-6">
            {products.filter((p) => p.stock > 0).slice(0, 4).map((p) => <ProductCard key={p.id} product={p} />)}
          </div>
        </section>
      )}
    </>
  );
}
