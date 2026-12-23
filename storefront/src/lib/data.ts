import { cacheLife, cacheTag } from "next/cache";
import { seedAnnouncements, seedCategories, seedHero, seedProducts } from "./seed";
import type { Announcement, Category, Hero, Product } from "./types";

// Public web config (same values as lib/firebase_options.dart). Reads go
// through the Firestore REST API so no Firebase SDK ships to the browser.
const PROJECT = process.env.FIREBASE_PROJECT_ID ?? "sk-collection-pk";
const API_KEY = process.env.FIREBASE_API_KEY ?? "AIzaSyDifPVdzqBR8WQz3HGxpEC4kN8puwhtHjk";
const BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;

type FsValue = Record<string, unknown>;

function decode(v: FsValue): unknown {
  if ("stringValue" in v) return v.stringValue;
  if ("integerValue" in v) return Number(v.integerValue);
  if ("doubleValue" in v) return v.doubleValue;
  if ("booleanValue" in v) return v.booleanValue;
  if ("nullValue" in v) return null;
  if ("timestampValue" in v) return v.timestampValue;
  if ("arrayValue" in v) {
    const values = (v.arrayValue as { values?: FsValue[] }).values ?? [];
    return values.map(decode);
  }
  if ("mapValue" in v) return decodeFields((v.mapValue as { fields?: Record<string, FsValue> }).fields);
  return undefined;
}

function decodeFields(fields: Record<string, FsValue> = {}): Record<string, unknown> {
  return Object.fromEntries(Object.entries(fields).map(([k, val]) => [k, decode(val)]));
}

async function fetchCollection(name: string): Promise<Record<string, unknown>[] | null> {
  try {
    const res = await fetch(`${BASE}/${name}?pageSize=300&key=${API_KEY}`);
    if (!res.ok) return null;
    const json = (await res.json()) as { documents?: { name: string; fields?: Record<string, FsValue> }[] };
    return (json.documents ?? []).map((d) => ({ id: d.name.split("/").pop(), ...decodeFields(d.fields) }));
  } catch {
    return null;
  }
}

async function fetchDoc(path: string): Promise<Record<string, unknown> | null> {
  try {
    const res = await fetch(`${BASE}/${path}?key=${API_KEY}`);
    if (!res.ok) return null;
    const json = (await res.json()) as { fields?: Record<string, FsValue> };
    return decodeFields(json.fields);
  } catch {
    return null;
  }
}

const s = (v: unknown, d = "") => (typeof v === "string" ? v : d);
const n = (v: unknown, d = 0) => (typeof v === "number" ? v : d);
const b = (v: unknown, d = false) => (typeof v === "boolean" ? v : d);
const arr = (v: unknown) => (Array.isArray(v) ? v.map(String) : []);

function toProduct(j: Record<string, unknown>): Product {
  return {
    id: s(j.id), name: s(j.name), slug: s(j.slug), sku: s(j.sku),
    categoryId: s(j.category_id), categoryName: s(j.category_name), categorySlug: s(j.category_slug),
    price: n(j.price), salePrice: typeof j.sale_price === "number" ? j.sale_price : null,
    stock: n(j.stock), image: s(j.image), gallery: arr(j.gallery),
    description: s(j.description), fabric: s(j.fabric), sizes: arr(j.sizes),
    isNewArrival: b(j.is_new_arrival), isFeatured: b(j.is_featured),
    rating: n(j.rating, 4.9), reviewCount: n(j.review_count), pieces: s(j.pieces, "3-Piece Suit"),
  };
}

function toCategory(j: Record<string, unknown>): Category {
  return {
    id: s(j.id), name: s(j.name), slug: s(j.slug), image: s(j.image),
    description: s(j.description), parentId: (j.parent_id as string) ?? null,
    sortOrder: n(j.sort_order), isFeatured: b(j.is_featured),
  };
}

export async function getProducts(): Promise<Product[]> {
  "use cache";
  cacheLife("minutes");
  cacheTag("products");
  const docs = await fetchCollection("products");
  return docs && docs.length ? docs.map(toProduct) : seedProducts;
}

export async function getCategories(): Promise<Category[]> {
  "use cache";
  cacheLife("minutes");
  cacheTag("categories");
  const docs = await fetchCollection("categories");
  const list = docs && docs.length ? docs.map(toCategory) : seedCategories;
  return list.sort((a, c) => a.sortOrder - c.sortOrder);
}

export async function getAnnouncements(): Promise<Announcement[]> {
  "use cache";
  cacheLife("minutes");
  const docs = await fetchCollection("announcements");
  if (!docs || !docs.length) return seedAnnouncements;
  return docs.map((j) => ({ id: s(j.id), message: s(j.message), isHot: b(j.is_hot) }));
}

export async function getHero(): Promise<Hero> {
  "use cache";
  cacheLife("minutes");
  const j = await fetchDoc("settings/hero");
  if (!j) return seedHero;
  return {
    eyebrow: s(j.eyebrow, seedHero.eyebrow),
    title: s(j.title, seedHero.title),
    description: s(j.description, seedHero.description),
    ctaLabel: s(j.cta_label, seedHero.ctaLabel),
    posterAsset: s(j.poster_asset, seedHero.posterAsset),
    videoUrl: s(j.video_url),
    videoEnabled: b(j.video_enabled),
  };
}
