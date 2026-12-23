"use client";

import Link from "next/link";
import { useHydrated } from "@/lib/cart";
import { useWishlist } from "@/lib/wishlist";
import type { Product } from "@/lib/types";
import { ProductCard } from "./product-card";

export function WishlistView({ products }: { products: Product[] }) {
  const slugs = useWishlist();
  const ready = useHydrated();
  // Keep saved order; silently drop products that were removed from the store.
  const items = slugs.map((s) => products.find((p) => p.slug === s)).filter((p): p is Product => !!p);

  if (!ready) return <div className="min-h-[50vh]" />;

  return (
    <div className="mx-auto max-w-[1600px] px-4 py-12 lg:px-10 lg:py-16">
      <div className="text-center">
        <p className="eyebrow text-stone">Saved for later</p>
        <h1 className="mt-4 font-serif text-5xl md:text-6xl">Wishlist</h1>
        {items.length > 0 && <p className="mt-4 text-stone">{items.length} {items.length === 1 ? "piece" : "pieces"}</p>}
      </div>

      {items.length ? (
        <div className="mt-12 grid grid-cols-2 gap-x-3 gap-y-10 md:grid-cols-3 lg:grid-cols-4 lg:gap-x-6 lg:gap-y-14">
          {items.map((p) => <ProductCard key={p.id} product={p} />)}
        </div>
      ) : (
        <div className="mx-auto mt-10 max-w-md text-center">
          <p className="text-stone">Tap the heart on any piece to save it here. Your wishlist is kept on this device.</p>
          <Link href="/collections/new-arrivals" className="mt-10 inline-block bg-ink px-10 py-4 text-[12px] tracking-[0.22em] text-white uppercase">Discover New Arrivals</Link>
        </div>
      )}
    </div>
  );
}
