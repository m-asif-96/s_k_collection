"use client";

import { useSyncExternalStore } from "react";

export type CartLine = { productId: string; slug: string; name: string; image: string; price: number; size: string; qty: number };

const KEY = "sk-cart";
const listeners = new Set<() => void>();
let cache: CartLine[] | null = null;
const EMPTY: CartLine[] = [];

function read(): CartLine[] {
  if (cache) return cache;
  try {
    cache = JSON.parse(localStorage.getItem(KEY) ?? "[]") as CartLine[];
  } catch {
    cache = [];
  }
  return cache;
}

function write(lines: CartLine[]) {
  cache = lines;
  localStorage.setItem(KEY, JSON.stringify(lines));
  listeners.forEach((l) => l());
}

function subscribe(l: () => void) {
  listeners.add(l);
  const onStorage = (e: StorageEvent) => e.key === KEY && ((cache = null), l());
  window.addEventListener("storage", onStorage);
  return () => {
    listeners.delete(l);
    window.removeEventListener("storage", onStorage);
  };
}

export function useCart() {
  return useSyncExternalStore(subscribe, read, () => EMPTY);
}

/** false during SSR/first paint, true once localStorage is readable. */
export function useHydrated() {
  return useSyncExternalStore(() => () => {}, () => true, () => false);
}

export function addToCart(line: CartLine) {
  const lines = read();
  const hit = lines.find((l) => l.productId === line.productId && l.size === line.size);
  write(hit ? lines.map((l) => (l === hit ? { ...l, qty: l.qty + line.qty } : l)) : [...lines, line]);
}

export function setQty(productId: string, size: string, qty: number) {
  write(read().flatMap((l) => (l.productId === productId && l.size === size ? (qty > 0 ? [{ ...l, qty }] : []) : [l])));
}

export function clearCart() {
  write([]);
}

/* Recently viewed — same storage pattern, slugs only. */
const RV = "sk-recent";
export function pushRecentlyViewed(slug: string) {
  try {
    const list = (JSON.parse(localStorage.getItem(RV) ?? "[]") as string[]).filter((s) => s !== slug);
    localStorage.setItem(RV, JSON.stringify([slug, ...list].slice(0, 12)));
  } catch {}
}
export function getRecentlyViewed(): string[] {
  try {
    return JSON.parse(localStorage.getItem(RV) ?? "[]") as string[];
  } catch {
    return [];
  }
}
