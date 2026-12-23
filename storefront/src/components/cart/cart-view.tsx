"use client";

import Image from "next/image";
import Link from "next/link";
import { setQty, useCart, useHydrated } from "@/lib/cart";
import { formatPKR, imgSrc } from "@/lib/format";
import { FreeShippingBar, Totals } from "./summary";

export function CartView() {
  const lines = useCart();
  const ready = useHydrated();
  const subtotal = lines.reduce((n, l) => n + l.price * l.qty, 0);
  const count = lines.reduce((n, l) => n + l.qty, 0);

  if (!ready) return <div className="min-h-[50vh]" />;

  if (!lines.length) {
    return (
      <div className="mx-auto flex min-h-[50vh] max-w-md flex-col items-center justify-center px-6 py-24 text-center">
        <h1 className="font-serif text-5xl">Your bag is empty</h1>
        <p className="mt-4 text-stone">Discover our latest lawn, pret and festive pieces.</p>
        <Link href="/collections/new-arrivals" className="mt-10 bg-ink px-10 py-4 text-[12px] tracking-[0.22em] text-white uppercase">Shop New Arrivals</Link>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-[1400px] px-4 py-12 lg:px-10 lg:py-16">
      <h1 className="font-serif text-5xl">Shopping Bag <span className="text-2xl text-stone">({count})</span></h1>

      <div className="mt-10 grid gap-12 lg:grid-cols-12">
        <ul className="divide-y divide-line border-y border-line lg:col-span-8">
          {lines.map((l) => (
            <li key={`${l.productId}-${l.size}`} className="flex gap-5 py-6">
              <Link href={`/products/${l.slug}`} className="relative aspect-[3/4] w-24 shrink-0 bg-sand sm:w-32">
                <Image src={imgSrc(l.image)} alt={l.name} fill sizes="128px" className="object-cover" />
              </Link>
              <div className="flex flex-1 flex-col">
                <div className="flex justify-between gap-4">
                  <div>
                    <Link href={`/products/${l.slug}`} className="link-underline">{l.name}</Link>
                    <p className="mt-1 text-sm text-stone">Size: {l.size}</p>
                    <p className="mt-1 text-sm text-stone">{formatPKR(l.price)}</p>
                  </div>
                  <p className="shrink-0">{formatPKR(l.price * l.qty)}</p>
                </div>
                <div className="mt-auto flex items-center justify-between pt-4">
                  <div className="flex items-center border border-line">
                    <button onClick={() => setQty(l.productId, l.size, l.qty - 1)} className="px-3 py-2" aria-label={`Decrease ${l.name}`}>−</button>
                    <span className="w-6 text-center text-sm">{l.qty}</span>
                    <button onClick={() => setQty(l.productId, l.size, Math.min(20, l.qty + 1))} className="px-3 py-2" aria-label={`Increase ${l.name}`}>+</button>
                  </div>
                  <button onClick={() => setQty(l.productId, l.size, 0)} className="link-underline text-xs tracking-[0.15em] text-stone uppercase">Remove</button>
                </div>
              </div>
            </li>
          ))}
        </ul>

        <aside className="lg:col-span-4">
          <div className="space-y-6 lg:sticky lg:top-[110px]">
            <FreeShippingBar subtotal={subtotal} />
            <Totals subtotal={subtotal} />
            <Link href="/checkout" className="block bg-ink py-4 text-center text-[12px] tracking-[0.22em] text-white uppercase transition-colors hover:bg-ink/85">
              Checkout
            </Link>
            <Link href="/collections/all" className="link-underline mx-auto block w-fit text-xs tracking-[0.15em] uppercase">Continue Shopping</Link>
            <p className="text-center text-xs text-stone">Cash on Delivery • 7-day exchange • Secure checkout</p>
          </div>
        </aside>
      </div>
    </div>
  );
}
