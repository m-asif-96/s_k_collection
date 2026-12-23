"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { addToCart, pushRecentlyViewed } from "@/lib/cart";
import { discountPercent, formatPKR, site } from "@/lib/format";
import type { Product } from "@/lib/types";
import { CloseIcon, HeartIcon } from "../icons";

const SIZE_CHART = [
  ["XS", "34", "38", "40"],
  ["S", "36", "40", "40"],
  ["M", "38", "42", "41"],
  ["L", "40", "44", "41"],
  ["XL", "42", "46", "42"],
];

export function BuyBox({ product: p }: { product: Product }) {
  const [size, setSize] = useState<string | null>(p.sizes.length === 1 ? p.sizes[0] : null);
  const [qty, setQty] = useState(1);
  const [error, setError] = useState(false);
  const [added, setAdded] = useState(false);
  const [guide, setGuide] = useState(false);
  const off = discountPercent(p.price, p.salePrice);
  const price = p.salePrice ?? p.price;
  const soldOut = p.stock <= 0;
  const low = !soldOut && p.stock <= 5;

  useEffect(() => pushRecentlyViewed(p.slug), [p.slug]);

  const add = () => {
    if (p.sizes.length && !size) return setError(true);
    addToCart({ productId: p.id, slug: p.slug, name: p.name, image: p.image, price, size: size ?? "One Size", qty });
    setAdded(true);
    setTimeout(() => setAdded(false), 2500);
  };

  const waText = encodeURIComponent(
    `Assalam o Alaikum! I'd like to order:\n${p.name} (${p.sku})\nSize: ${size ?? "—"}  Qty: ${qty}\nPrice: ${formatPKR(price)}\n${site.url}/products/${p.slug}`,
  );

  return (
    <div>
      <p className="eyebrow text-stone">
        <Link href={`/collections/${p.categorySlug}`} className="link-underline">{p.categoryName}</Link>
      </p>
      <h1 className="mt-3 font-serif text-4xl leading-tight lg:text-5xl">{p.name}</h1>
      <div className="mt-4 flex items-baseline gap-3">
        <span className={`text-xl ${off ? "text-sale" : ""}`}>{formatPKR(price)}</span>
        {off > 0 && (
          <>
            <span className="text-stone line-through">{formatPKR(p.price)}</span>
            <span className="bg-sale px-2 py-0.5 text-[10px] tracking-[0.18em] text-white uppercase">Save {off}%</span>
          </>
        )}
      </div>
      <p className="mt-1 text-xs text-stone">Tax included. Free delivery over Rs. 5,000.</p>

      {p.pieces && <p className="mt-6 text-sm">{p.pieces}{p.fabric ? ` · ${p.fabric}` : ""}</p>}

      {/* Size */}
      {p.sizes.length > 0 && (
        <div className="mt-8">
          <div className="flex items-center justify-between">
            <p className="eyebrow">Size{size ? `: ${size}` : ""}</p>
            <button onClick={() => setGuide(true)} className="link-underline text-xs">Size Guide</button>
          </div>
          <div className="mt-3 grid grid-cols-5 gap-2" role="radiogroup" aria-label="Size">
            {p.sizes.map((s) => (
              <button
                key={s}
                role="radio"
                aria-checked={size === s}
                disabled={soldOut}
                onClick={() => (setSize(s), setError(false))}
                className={`border py-3 text-sm transition-colors disabled:cursor-not-allowed disabled:opacity-40 ${size === s ? "border-ink bg-ink text-white" : "border-line hover:border-ink"}`}
              >
                {s}
              </button>
            ))}
          </div>
          {error && <p className="mt-2 text-sm text-sale" role="alert">Please select a size.</p>}
        </div>
      )}

      {low && <p className="mt-5 flex items-center gap-2 text-sm"><span className="h-2 w-2 rounded-full bg-sale" /> Only {p.stock} left — order soon</p>}

      {/* Actions */}
      <div className="mt-6 flex gap-2">
        <div className="flex items-center border border-line">
          <button onClick={() => setQty((q) => Math.max(1, q - 1))} className="px-4 py-4" aria-label="Decrease quantity" disabled={soldOut}>−</button>
          <span className="w-6 text-center text-sm" aria-live="polite">{qty}</span>
          <button onClick={() => setQty((q) => Math.min(p.stock || 1, q + 1))} className="px-4 py-4" aria-label="Increase quantity" disabled={soldOut}>+</button>
        </div>
        <button
          onClick={add}
          disabled={soldOut}
          className="flex-1 bg-ink py-4 text-[12px] tracking-[0.22em] text-white uppercase transition-colors hover:bg-ink/85 disabled:bg-stone"
        >
          {soldOut ? "Sold Out" : added ? "Added to Bag ✓" : "Add to Bag"}
        </button>
        <button className="border border-line px-4 transition-colors hover:border-ink" aria-label="Add to wishlist">
          <HeartIcon />
        </button>
      </div>
      <a
        href={`https://wa.me/${site.whatsapp}?text=${waText}`}
        target="_blank"
        rel="noopener noreferrer"
        className="mt-2 flex w-full items-center justify-center gap-2 border border-ink py-4 text-[12px] tracking-[0.22em] uppercase transition-colors hover:bg-ink hover:text-white"
      >
        Order on WhatsApp
      </a>

      <ul className="mt-8 grid grid-cols-3 border-y border-line py-5 text-center text-[11px] leading-snug text-stone">
        <li>Cash on<br />Delivery</li>
        <li className="border-x border-line">2–4 Day<br />Delivery</li>
        <li>7-Day<br />Exchange</li>
      </ul>

      {guide && (
        <div className="fixed inset-0 z-[80] flex items-end justify-center bg-black/40 sm:items-center" onClick={() => setGuide(false)} role="dialog" aria-modal aria-label="Size guide">
          <div className="w-full max-w-lg bg-white p-6 sm:p-8" onClick={(e) => e.stopPropagation()}>
            <div className="flex items-center justify-between">
              <h2 className="font-serif text-3xl">Size Guide</h2>
              <button onClick={() => setGuide(false)} aria-label="Close" className="p-1"><CloseIcon /></button>
            </div>
            <p className="mt-2 text-sm text-stone">Garment measurements in inches.</p>
            <table className="mt-6 w-full text-left text-sm">
              <thead className="eyebrow text-stone">
                <tr className="border-b border-line"><th className="py-3">Size</th><th>Bust</th><th>Hip</th><th>Length</th></tr>
              </thead>
              <tbody>
                {SIZE_CHART.map((r) => (
                  <tr key={r[0]} className="border-b border-line">{r.map((c, i) => <td key={i} className="py-3">{c}</td>)}</tr>
                ))}
              </tbody>
            </table>
            <p className="mt-4 text-xs text-stone">Between sizes? We recommend sizing up. Unsure — message us on WhatsApp.</p>
          </div>
        </div>
      )}
    </div>
  );
}
