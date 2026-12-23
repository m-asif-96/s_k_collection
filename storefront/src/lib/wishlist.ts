"use client";

import { useSyncExternalStore } from "react";

const KEY = "sk-wishlist";
const listeners = new Set<() => void>();
let cache: string[] | null = null;
const EMPTY: string[] = [];

function read(): string[] {
  if (cache) return cache;
  try {
    cache = JSON.parse(localStorage.getItem(KEY) ?? "[]") as string[];
  } catch {
    cache = [];
  }
  return cache;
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

/** Product slugs, most recently saved first. */
export function useWishlist() {
  return useSyncExternalStore(subscribe, read, () => EMPTY);
}

export function toggleWishlist(slug: string) {
  const list = read();
  cache = list.includes(slug) ? list.filter((s) => s !== slug) : [slug, ...list];
  localStorage.setItem(KEY, JSON.stringify(cache));
  listeners.forEach((l) => l());
}
