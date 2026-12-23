"use client";

import Image from "next/image";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { placeOrder, type CheckoutResult } from "@/app/checkout/actions";
import { clearCart, useCart, useHydrated } from "@/lib/cart";
import { formatPKR, imgSrc } from "@/lib/format";
import { CITIES, shippingFor } from "@/lib/shop";
import { FreeShippingBar, Totals } from "./summary";

type Field = "name" | "email" | "phone" | "address" | "city";

export function CheckoutForm() {
  const lines = useCart();
  const ready = useHydrated();
  const router = useRouter();
  const [pending, start] = useTransition();
  const [result, setResult] = useState<Extract<CheckoutResult, { ok: false }> | null>(null);
  const subtotal = lines.reduce((n, l) => n + l.price * l.qty, 0);

  if (!ready) return <div className="min-h-[60vh]" />;
  if (!lines.length) {
    return (
      <div className="mx-auto max-w-md px-6 py-24 text-center">
        <h1 className="font-serif text-4xl">Your bag is empty</h1>
        <Link href="/collections/all" className="mt-8 inline-block bg-ink px-10 py-4 text-[12px] tracking-[0.22em] text-white uppercase">Shop All</Link>
      </div>
    );
  }

  const submit = (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    const f = new FormData(e.currentTarget);
    const get = (k: string) => String(f.get(k) ?? "");
    start(async () => {
      const res = await placeOrder({
        name: get("name"), email: get("email"), phone: get("phone"),
        address: get("address"), city: get("city"), notes: get("notes"),
        items: lines.map((l) => ({ productId: l.productId, size: l.size, qty: l.qty })),
      });
      if (res.ok) {
        clearCart();
        router.push(`/orders/${res.orderNumber}`);
      } else {
        setResult(res);
        window.scrollTo({ top: 0, behavior: "smooth" });
      }
    });
  };

  const err = (k: Field) => result?.fields?.[k];
  const input = (k: Field, label: string, props: React.InputHTMLAttributes<HTMLInputElement> = {}) => (
    <div>
      <label htmlFor={k} className="mb-1.5 block text-xs tracking-[0.12em] text-stone uppercase">{label}</label>
      <input
        id={k}
        name={k}
        aria-invalid={!!err(k)}
        aria-describedby={err(k) ? `${k}-err` : undefined}
        className={`w-full border bg-white px-4 py-3.5 outline-none transition-colors focus:border-ink ${err(k) ? "border-sale" : "border-line"}`}
        {...props}
      />
      {err(k) && <p id={`${k}-err`} className="mt-1.5 text-sm text-sale">{err(k)}</p>}
    </div>
  );

  return (
    <div className="mx-auto max-w-[1400px] px-4 py-12 lg:px-10 lg:py-16">
      <h1 className="font-serif text-5xl">Checkout</h1>

      <div className="mt-10 grid gap-12 lg:grid-cols-12">
        <form onSubmit={submit} noValidate className="space-y-10 lg:col-span-7">
          {result && <p role="alert" className="border border-sale bg-sale/5 px-4 py-3 text-sm text-sale">{result.error}</p>}

          <fieldset className="space-y-5">
            <legend className="eyebrow mb-5">Contact</legend>
            {input("name", "Full name", { autoComplete: "name", required: true })}
            <div className="grid gap-5 sm:grid-cols-2">
              {input("phone", "Mobile number", { type: "tel", inputMode: "tel", autoComplete: "tel", placeholder: "03XX XXXXXXX", required: true })}
              {input("email", "Email (optional)", { type: "email", autoComplete: "email" })}
            </div>
          </fieldset>

          <fieldset className="space-y-5">
            <legend className="eyebrow mb-5">Delivery Address</legend>
            {input("address", "House, street, area", { autoComplete: "street-address", required: true })}
            {input("city", "City", { list: "cities", autoComplete: "address-level2", required: true })}
            <datalist id="cities">{CITIES.map((c) => <option key={c} value={c} />)}</datalist>
            <div>
              <label htmlFor="notes" className="mb-1.5 block text-xs tracking-[0.12em] text-stone uppercase">Order notes (optional)</label>
              <textarea id="notes" name="notes" rows={3} maxLength={500} className="w-full border border-line px-4 py-3.5 outline-none focus:border-ink" placeholder="Landmark, preferred delivery time…" />
            </div>
          </fieldset>

          <fieldset>
            <legend className="eyebrow mb-5">Payment</legend>
            <label className="flex items-start gap-4 border border-ink p-5">
              <input type="radio" name="payment" defaultChecked className="mt-1 accent-ink" />
              <span>
                <span className="block">Cash on Delivery</span>
                <span className="mt-1 block text-sm text-stone">Pay in cash when your order arrives. Inspect before you pay.</span>
              </span>
            </label>
            <div className="mt-2 flex items-start gap-4 border border-line p-5 text-stone">
              <input type="radio" disabled className="mt-1" aria-label="Online payment (coming soon)" />
              <span>
                <span className="block">JazzCash / Easypaisa / Card</span>
                <span className="mt-1 block text-sm">Coming soon</span>
              </span>
            </div>
          </fieldset>

          <button disabled={pending} className="w-full bg-ink py-5 text-[12px] tracking-[0.22em] text-white uppercase transition-colors hover:bg-ink/85 disabled:bg-stone">
            {pending ? "Placing your order…" : `Place Order · ${formatPKR(subtotal + shippingFor(subtotal))}`}
          </button>
          <p className="text-center text-xs text-stone">By placing your order you agree to our exchange and delivery policies.</p>
        </form>

        <aside className="lg:col-span-5">
          <div className="space-y-6 bg-ivory p-6 lg:sticky lg:top-[110px] lg:p-8">
            <p className="eyebrow">Order Summary</p>
            <ul className="space-y-4">
              {lines.map((l) => (
                <li key={`${l.productId}-${l.size}`} className="flex gap-4">
                  <div className="relative aspect-[3/4] w-16 shrink-0 bg-sand">
                    <Image src={imgSrc(l.image)} alt="" fill sizes="64px" className="object-cover" />
                    <span className="absolute -top-2 -right-2 flex h-5 min-w-5 items-center justify-center rounded-full bg-ink px-1 text-[10px] text-white">{l.qty}</span>
                  </div>
                  <div className="flex-1 text-sm">
                    <p>{l.name}</p>
                    <p className="text-stone">Size {l.size}</p>
                  </div>
                  <p className="text-sm">{formatPKR(l.price * l.qty)}</p>
                </li>
              ))}
            </ul>
            <FreeShippingBar subtotal={subtotal} />
            <Totals subtotal={subtotal} />
          </div>
        </aside>
      </div>
    </div>
  );
}
