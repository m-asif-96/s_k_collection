import { formatPKR } from "@/lib/format";
import { FREE_SHIPPING_THRESHOLD, shippingFor } from "@/lib/shop";

export function FreeShippingBar({ subtotal }: { subtotal: number }) {
  const left = FREE_SHIPPING_THRESHOLD - subtotal;
  const pct = Math.min(100, (subtotal / FREE_SHIPPING_THRESHOLD) * 100);
  return (
    <div className="bg-ivory px-5 py-4">
      <p className="text-sm">
        {left > 0 ? <>You&apos;re <strong className="font-medium">{formatPKR(left)}</strong> away from free delivery.</> : <>You&apos;ve unlocked <strong className="font-medium">free delivery</strong>.</>}
      </p>
      <div className="mt-3 h-[2px] bg-line"><div className="h-[2px] bg-ink transition-all duration-500" style={{ width: `${pct}%` }} /></div>
    </div>
  );
}

export function Totals({ subtotal }: { subtotal: number }) {
  const ship = shippingFor(subtotal);
  return (
    <dl className="space-y-3 text-sm">
      <div className="flex justify-between"><dt className="text-stone">Subtotal</dt><dd>{formatPKR(subtotal)}</dd></div>
      <div className="flex justify-between"><dt className="text-stone">Delivery</dt><dd>{ship ? formatPKR(ship) : "Free"}</dd></div>
      <div className="flex justify-between border-t border-line pt-4 text-base"><dt>Total</dt><dd className="font-medium">{formatPKR(subtotal + ship)}</dd></div>
    </dl>
  );
}
