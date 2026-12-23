"use client";

import { useEffect, useState } from "react";
import type { Announcement } from "@/lib/types";

export function AnnouncementBar({ items }: { items: Announcement[] }) {
  const [i, setI] = useState(0);

  useEffect(() => {
    if (items.length < 2) return;
    const t = setInterval(() => setI((v) => (v + 1) % items.length), 4500);
    return () => clearInterval(t);
  }, [items.length]);

  if (!items.length) return null;

  return (
    <div className="relative h-9 overflow-hidden bg-ink text-[11px] tracking-[0.2em] text-white uppercase">
      {items.map((a, idx) => (
        <p
          key={a.id}
          aria-hidden={idx !== i}
          className={`absolute inset-0 flex items-center justify-center px-4 text-center transition-all duration-700 ${
            idx === i ? "translate-y-0 opacity-100" : "translate-y-3 opacity-0"
          }`}
        >
          {a.message}
        </p>
      ))}
    </div>
  );
}
