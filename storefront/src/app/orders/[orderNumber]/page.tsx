import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";
import { formatPKR, imgSrc, site } from "@/lib/format";
import { readOrder } from "@/lib/orders";

type Props = { params: Promise<{ orderNumber: string }> };

export const metadata: Metadata = { title: "Order Confirmed", robots: { index: false } };

// Orders are created at runtime; one placeholder satisfies Cache Components' build validation.
export function generateStaticParams() {
  return [{ orderNumber: "SK-0000-000000" }];
}

export default function OrderPage({ params }: Props) {
  return (
    <Suspense fallback={<div className="min-h-[60vh]" />}>
      <Order params={params} />
    </Suspense>
  );
}

const STEPS = ["confirmed", "shipped", "delivered"];

async function Order({ params }: Props) {
  const { orderNumber } = await params;
  const o = await readOrder(orderNumber);
  if (!o) notFound();

  const firstName = o.customerName.split(" ")[0];
  const step = Math.max(0, STEPS.indexOf(o.status));
  const masked = o.phone.replace(/^(\d{4})\d+(\d{3})$/, "$1 ••••$2");

  return (
    <div className="mx-auto max-w-3xl px-4 py-16 lg:py-24">
      <div className="text-center">
        <p className="eyebrow text-stone">Order {o.orderNumber}</p>
        <h1 className="mt-4 font-serif text-5xl md:text-6xl">Thank you, {firstName}.</h1>
        <p className="mx-auto mt-4 max-w-md text-stone">
          Your order is confirmed. Our team will call you on {masked} to verify before dispatch to {o.city}.
        </p>
      </div>

      {o.status === "cancelled" ? (
        <p className="mt-12 text-center text-sale">This order has been cancelled.</p>
      ) : (
        <ol className="mt-14 grid grid-cols-3 text-center text-[11px] tracking-[0.18em] uppercase">
          {STEPS.map((s, i) => (
            <li key={s} className="relative">
              <span className={`mx-auto block h-3 w-3 rounded-full ${i <= step ? "bg-ink" : "border border-line bg-white"}`} />
              {i > 0 && <span className={`absolute top-[5px] right-1/2 h-px w-full -translate-x-1.5 ${i <= step ? "bg-ink" : "bg-line"}`} />}
              <span className={`mt-3 block ${i <= step ? "" : "text-stone"}`}>{s}</span>
            </li>
          ))}
        </ol>
      )}

      <div className="mt-14 border-t border-line">
        <ul className="divide-y divide-line">
          {o.items.map((i, idx) => (
            <li key={idx} className="flex gap-4 py-5">
              <div className="relative aspect-[3/4] w-16 shrink-0 bg-sand">
                <Image src={imgSrc(i.image)} alt="" fill sizes="64px" className="object-cover" />
              </div>
              <div className="flex-1 text-sm">
                <p>{i.name}</p>
                <p className="text-stone">Size {i.size} · Qty {i.qty}</p>
              </div>
              <p className="text-sm">{formatPKR(i.price * i.qty)}</p>
            </li>
          ))}
        </ul>
        <dl className="space-y-3 border-t border-line pt-5 text-sm">
          <div className="flex justify-between"><dt className="text-stone">Subtotal</dt><dd>{formatPKR(o.subtotal)}</dd></div>
          <div className="flex justify-between"><dt className="text-stone">Delivery</dt><dd>{o.shippingFee ? formatPKR(o.shippingFee) : "Free"}</dd></div>
          <div className="flex justify-between text-base"><dt>Total · Cash on Delivery</dt><dd className="font-medium">{formatPKR(o.total)}</dd></div>
        </dl>
      </div>

      <div className="mt-12 flex flex-col justify-center gap-3 sm:flex-row">
        <Link href="/collections/new-arrivals" className="bg-ink px-10 py-4 text-center text-[12px] tracking-[0.22em] text-white uppercase">Continue Shopping</Link>
        <a
          href={`https://wa.me/${site.whatsapp}?text=${encodeURIComponent(`Hi! I'd like an update on my order ${o.orderNumber}.`)}`}
          target="_blank"
          rel="noopener noreferrer"
          className="border border-ink px-10 py-4 text-center text-[12px] tracking-[0.22em] uppercase"
        >
          Ask on WhatsApp
        </a>
      </div>
    </div>
  );
}
