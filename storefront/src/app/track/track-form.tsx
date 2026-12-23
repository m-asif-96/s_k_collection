"use client";

import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { findOrder } from "./actions";

export function TrackForm() {
  const router = useRouter();
  const [error, setError] = useState<string | null>(null);
  const [pending, start] = useTransition();

  return (
    <form
      className="space-y-5"
      onSubmit={(e) => {
        e.preventDefault();
        const f = new FormData(e.currentTarget);
        start(async () => {
          const res = await findOrder(String(f.get("order")), String(f.get("phone")));
          if (res.ok) router.push(`/orders/${res.orderNumber}`);
          else setError(res.error);
        });
      }}
    >
      {error && <p role="alert" className="border border-sale bg-sale/5 px-4 py-3 text-sm text-sale">{error}</p>}
      <div>
        <label htmlFor="order" className="mb-1.5 block text-xs tracking-[0.12em] text-stone uppercase">Order number</label>
        <input id="order" name="order" required placeholder="SK-2026-123456" autoCapitalize="characters" className="w-full border border-line px-4 py-3.5 outline-none focus:border-ink" />
      </div>
      <div>
        <label htmlFor="phone" className="mb-1.5 block text-xs tracking-[0.12em] text-stone uppercase">Mobile number</label>
        <input id="phone" name="phone" type="tel" inputMode="tel" required placeholder="03XX XXXXXXX" className="w-full border border-line px-4 py-3.5 outline-none focus:border-ink" />
      </div>
      <button disabled={pending} className="w-full bg-ink py-4 text-[12px] tracking-[0.22em] text-white uppercase disabled:bg-stone">
        {pending ? "Finding your order…" : "Track Order"}
      </button>
    </form>
  );
}
