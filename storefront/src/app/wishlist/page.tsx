import type { Metadata } from "next";
import { WishlistView } from "@/components/wishlist-view";
import { getProducts } from "@/lib/data";

export const metadata: Metadata = { title: "Wishlist", robots: { index: false } };

export default async function WishlistPage() {
  return <WishlistView products={await getProducts()} />;
}
