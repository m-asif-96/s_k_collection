import Image from "next/image";
import Link from "next/link";
import { discountPercent, formatPKR, imgSrc } from "@/lib/format";
import type { Product } from "@/lib/types";
import { WishlistButton } from "./wishlist-button";

export function ProductCard({ product: p, priority = false }: { product: Product; priority?: boolean }) {
  const off = discountPercent(p.price, p.salePrice);
  const alt = p.gallery.find((g) => g !== p.image);
  const soldOut = p.stock <= 0;

  return (
    <Link href={`/products/${p.slug}`} className="group block">
      <div className="relative aspect-[3/4] overflow-hidden bg-sand">
        <Image
          src={imgSrc(p.image)}
          alt={p.name}
          fill
          priority={priority}
          sizes="(min-width:1024px) 25vw, (min-width:640px) 33vw, 50vw"
          className={`object-cover transition-all duration-[900ms] ease-out group-hover:scale-[1.04] ${alt ? "group-hover:opacity-0" : ""}`}
        />
        {alt && (
          <Image
            src={imgSrc(alt)}
            alt=""
            fill
            sizes="(min-width:1024px) 25vw, (min-width:640px) 33vw, 50vw"
            className="object-cover opacity-0 transition-opacity duration-700 group-hover:opacity-100"
          />
        )}
        <WishlistButton slug={p.slug} name={p.name} />
        <div className="absolute top-3 left-3 flex flex-col gap-1.5">
          {p.isNewArrival && <span className="bg-white px-2 py-1 text-[10px] tracking-[0.18em] uppercase">New</span>}
          {off > 0 && <span className="bg-sale px-2 py-1 text-[10px] tracking-[0.18em] text-white uppercase">-{off}%</span>}
        </div>
        {soldOut ? (
          <span className="absolute inset-x-0 bottom-0 bg-white/90 py-3 text-center text-[11px] tracking-[0.2em] uppercase">Sold Out</span>
        ) : (
          <span className="absolute inset-x-3 bottom-3 hidden translate-y-2 bg-white/95 py-3 text-center text-[11px] tracking-[0.2em] uppercase opacity-0 transition-all duration-300 group-hover:translate-y-0 group-hover:opacity-100 md:block">
            Quick View
          </span>
        )}
      </div>
      <div className="mt-4 space-y-1">
        <p className="text-[11px] tracking-[0.18em] text-stone uppercase">{p.categoryName}</p>
        <h3 className="text-[15px] leading-snug">{p.name}</h3>
        <p className="text-sm">
          {off > 0 ? (
            <>
              <span className="text-sale">{formatPKR(p.salePrice!)}</span>
              <span className="ml-2 text-stone line-through">{formatPKR(p.price)}</span>
            </>
          ) : (
            formatPKR(p.price)
          )}
        </p>
      </div>
    </Link>
  );
}
