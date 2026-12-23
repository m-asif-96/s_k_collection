"use client";

import { toggleWishlist, useWishlist } from "@/lib/wishlist";
import { HeartIcon } from "./icons";

type Props = { slug: string; name: string; variant?: "card" | "box" };

export function WishlistButton({ slug, name, variant = "card" }: Props) {
  const saved = useWishlist().includes(slug);
  const label = saved ? `Remove ${name} from wishlist` : `Save ${name} to wishlist`;

  return (
    <button
      type="button"
      aria-pressed={saved}
      aria-label={label}
      title={saved ? "Saved" : "Save"}
      onClick={(e) => {
        // Cards are links; keep the click from navigating.
        e.preventDefault();
        e.stopPropagation();
        toggleWishlist(slug);
      }}
      className={
        variant === "card"
          ? "absolute top-2 right-2 z-10 flex h-9 w-9 items-center justify-center rounded-full bg-white/85 backdrop-blur transition-transform hover:scale-110"
          : "flex items-center justify-center border border-line px-4 transition-colors hover:border-ink"
      }
    >
      <HeartIcon width={variant === "card" ? 17 : 20} className={saved ? "fill-sale stroke-sale" : ""} />
    </button>
  );
}
