"use client";

import { useSyncExternalStore } from "react";
import { getRecentlyViewed } from "@/lib/cart";
import type { Product } from "@/lib/types";
import { ProductCard } from "../product-card";

const noop = () => () => {};
const EMPTY = "[]";

export function RecentlyViewed({ products, exclude }: { products: Product[]; exclude: string }) {
  // Snapshot as a string so the store value is stable between renders.
  const raw = useSyncExternalStore(noop, () => JSON.stringify(getRecentlyViewed()), () => EMPTY);
  const slugs = (JSON.parse(raw) as string[]).filter((s) => s !== exclude);
  const items = slugs.map((s) => products.find((p) => p.slug === s)).filter((p): p is Product => !!p).slice(0, 4);
  if (!items.length) return null;

  return (
    <section className="mx-auto max-w-[1600px] px-4 pb-24 lg:px-10">
      <h2 className="mb-10 font-serif text-3xl md:text-4xl">Recently Viewed</h2>
      <div className="grid grid-cols-2 gap-x-3 gap-y-10 lg:grid-cols-4 lg:gap-x-6">
        {items.map((p) => <ProductCard key={p.id} product={p} />)}
      </div>
    </section>
  );
}
