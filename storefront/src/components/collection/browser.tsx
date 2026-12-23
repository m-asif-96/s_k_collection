"use client";

import Link from "next/link";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { useEffect, useMemo, useState } from "react";
import { discountPercent } from "@/lib/format";
import type { Category, Product } from "@/lib/types";
import { ProductCard } from "../product-card";
import { CloseIcon } from "../icons";

const SORTS = {
  featured: "Featured",
  newest: "Newest",
  "price-asc": "Price: Low to High",
  "price-desc": "Price: High to Low",
  discount: "Biggest Discount",
} as const;
type SortKey = keyof typeof SORTS;

const PRICES = [
  { key: "u5", label: "Under Rs. 5,000", min: 0, max: 5000 },
  { key: "5-10", label: "Rs. 5,000 – 10,000", min: 5000, max: 10000 },
  { key: "10-15", label: "Rs. 10,000 – 15,000", min: 10000, max: 15000 },
  { key: "15p", label: "Rs. 15,000 & above", min: 15000, max: Infinity },
];

const SIZE_ORDER = ["XXS", "XS", "S", "M", "L", "XL", "XXL", "3XL"];
const PAGE = 12;

type Filters = { sizes: string[]; prices: string[]; cats: string[]; inStock: boolean; onSale: boolean; sort: SortKey };
const EMPTY: Filters = { sizes: [], prices: [], cats: [], inStock: false, onSale: false, sort: "featured" };

type Props = { products: Product[]; categories: Category[] };

const list = (q: URLSearchParams, k: string) => q.get(k)?.split(",").filter(Boolean) ?? [];

function parse(q: URLSearchParams | null): Filters {
  if (!q) return EMPTY;
  const sort = q.get("sort") as SortKey | null;
  return {
    sizes: list(q, "size"),
    prices: list(q, "price"),
    cats: list(q, "category"),
    inStock: q.get("stock") === "1",
    onSale: q.get("sale") === "1",
    sort: sort && sort in SORTS ? sort : "featured",
  };
}

function serialize(f: Filters, keep?: string | null) {
  const q = new URLSearchParams();
  if (keep) q.set("q", keep); // search term survives filter changes
  if (f.sizes.length) q.set("size", f.sizes.join(","));
  if (f.prices.length) q.set("price", f.prices.join(","));
  if (f.cats.length) q.set("category", f.cats.join(","));
  if (f.inStock) q.set("stock", "1");
  if (f.onSale) q.set("sale", "1");
  if (f.sort !== "featured") q.set("sort", f.sort);
  return q.toString();
}

const effective = (p: Product) => p.salePrice ?? p.price;

/** Reads filters from the URL; must sit inside <Suspense>. */
export function CollectionBrowserWithParams(props: Props) {
  const params = useSearchParams();
  return <CollectionBrowser {...props} query={params} />;
}

export function CollectionBrowser({ products, categories, query }: Props & { query: URLSearchParams | null }) {
  const router = useRouter();
  const pathname = usePathname();
  const [f, setF] = useState<Filters>(() => parse(query));
  const [panel, setPanel] = useState(true); // desktop sidebar
  const [sheet, setSheet] = useState(false); // mobile drawer
  const [dense, setDense] = useState(false);
  const [shown, setShown] = useState(PAGE);

  const update = (next: Partial<Filters>) => {
    const merged = { ...f, ...next };
    setF(merged);
    setShown(PAGE);
    if (query) {
      const qs = serialize(merged, query.get("q"));
      router.replace(qs ? `${pathname}?${qs}` : pathname, { scroll: false });
    }
  };
  const toggle = (key: "sizes" | "prices" | "cats", v: string) =>
    update({ [key]: f[key].includes(v) ? f[key].filter((x) => x !== v) : [...f[key], v] });

  useEffect(() => {
    document.body.style.overflow = sheet ? "hidden" : "";
    return () => { document.body.style.overflow = ""; };
  }, [sheet]);

  const sizes = useMemo(() => {
    const all = new Set(products.flatMap((p) => p.sizes));
    return [...all].sort((a, b) => (SIZE_ORDER.indexOf(a) + 1 || 99) - (SIZE_ORDER.indexOf(b) + 1 || 99));
  }, [products]);
  const cats = useMemo(() => categories.filter((c) => products.some((p) => p.categoryId === c.id)), [categories, products]);
  const hasSale = products.some((p) => discountPercent(p.price, p.salePrice) > 0);

  const results = useMemo(() => {
    const ranges = PRICES.filter((r) => f.prices.includes(r.key));
    const out = products.filter((p) => {
      if (f.sizes.length && !p.sizes.some((s) => f.sizes.includes(s))) return false;
      if (f.cats.length && !f.cats.includes(p.categoryId)) return false;
      if (f.inStock && p.stock <= 0) return false;
      if (f.onSale && !discountPercent(p.price, p.salePrice)) return false;
      if (ranges.length && !ranges.some((r) => effective(p) >= r.min && effective(p) < r.max)) return false;
      return true;
    });
    const by: Record<SortKey, (a: Product, b: Product) => number> = {
      featured: (a, b) => Number(b.stock > 0) - Number(a.stock > 0) || Number(b.isFeatured) - Number(a.isFeatured),
      newest: (a, b) => Number(b.isNewArrival) - Number(a.isNewArrival),
      "price-asc": (a, b) => effective(a) - effective(b),
      "price-desc": (a, b) => effective(b) - effective(a),
      discount: (a, b) => discountPercent(b.price, b.salePrice) - discountPercent(a.price, a.salePrice),
    };
    return out.sort(by[f.sort]);
  }, [products, f]);

  const chips: { label: string; clear: () => void }[] = [
    ...f.cats.map((id) => ({ label: categories.find((c) => c.id === id)?.name ?? id, clear: () => toggle("cats", id) })),
    ...f.sizes.map((s) => ({ label: `Size ${s}`, clear: () => toggle("sizes", s) })),
    ...f.prices.map((k) => ({ label: PRICES.find((r) => r.key === k)?.label ?? k, clear: () => toggle("prices", k) })),
    ...(f.inStock ? [{ label: "In stock", clear: () => update({ inStock: false }) }] : []),
    ...(f.onSale ? [{ label: "On sale", clear: () => update({ onSale: false }) }] : []),
  ];
  const clearAll = () => update({ ...EMPTY, sort: f.sort });

  const filterBody = (
    <div className="space-y-8">
      {cats.length > 1 && (
        <Group title="Category">
          {cats.map((c) => (
            <Check key={c.id} label={c.name} checked={f.cats.includes(c.id)} onChange={() => toggle("cats", c.id)} />
          ))}
        </Group>
      )}
      {sizes.length > 0 && (
        <Group title="Size">
          <div className="grid grid-cols-4 gap-2">
            {sizes.map((s) => (
              <button
                key={s}
                onClick={() => toggle("sizes", s)}
                aria-pressed={f.sizes.includes(s)}
                className={`border py-2.5 text-xs transition-colors ${f.sizes.includes(s) ? "border-ink bg-ink text-white" : "border-line hover:border-ink"}`}
              >
                {s}
              </button>
            ))}
          </div>
        </Group>
      )}
      <Group title="Price">
        {PRICES.map((r) => (
          <Check key={r.key} label={r.label} checked={f.prices.includes(r.key)} onChange={() => toggle("prices", r.key)} />
        ))}
      </Group>
      <Group title="Availability">
        <Check label="In stock only" checked={f.inStock} onChange={() => update({ inStock: !f.inStock })} />
        {hasSale && <Check label="On sale" checked={f.onSale} onChange={() => update({ onSale: !f.onSale })} />}
      </Group>
    </div>
  );

  return (
    <section className="mx-auto max-w-[1600px] px-4 pb-24 lg:px-10">
      {/* Toolbar */}
      <div className="sticky top-[72px] z-30 -mx-4 flex items-center justify-between gap-4 border-y border-line bg-white/95 px-4 py-3 backdrop-blur lg:top-[84px] lg:-mx-10 lg:px-10">
        <div className="flex items-center gap-6">
          <button onClick={() => setSheet(true)} className="text-[12px] tracking-[0.2em] uppercase lg:hidden">
            Filter{chips.length ? ` (${chips.length})` : ""}
          </button>
          <button onClick={() => setPanel((v) => !v)} className="hidden text-[12px] tracking-[0.2em] uppercase lg:block">
            <span className="link-underline">{panel ? "Hide Filters" : "Show Filters"}</span>
            {chips.length ? ` (${chips.length})` : ""}
          </button>
          <span className="hidden text-sm text-stone sm:inline">{results.length} {results.length === 1 ? "style" : "styles"}</span>
        </div>
        <div className="flex items-center gap-6">
          <div className="hidden items-center gap-2 lg:flex" role="group" aria-label="Grid density">
            {[false, true].map((d) => (
              <button key={String(d)} onClick={() => setDense(d)} aria-pressed={dense === d} aria-label={d ? "4 per row" : "3 per row"} className={`flex gap-0.5 p-1 ${dense === d ? "opacity-100" : "opacity-30"}`}>
                {Array.from({ length: d ? 4 : 3 }).map((_, i) => <span key={i} className="h-3.5 w-1.5 bg-ink" />)}
              </button>
            ))}
          </div>
          <label className="flex items-center gap-2 text-[12px] tracking-[0.2em] uppercase">
            <span className="hidden sm:inline">Sort</span>
            <select value={f.sort} onChange={(e) => update({ sort: e.target.value as SortKey })} className="cursor-pointer bg-transparent text-[12px] tracking-normal normal-case outline-none">
              {Object.entries(SORTS).map(([k, v]) => <option key={k} value={k}>{v}</option>)}
            </select>
          </label>
        </div>
      </div>

      {chips.length > 0 && (
        <div className="flex flex-wrap items-center gap-2 pt-5">
          {chips.map((c) => (
            <button key={c.label} onClick={c.clear} className="flex items-center gap-2 border border-line px-3 py-1.5 text-xs hover:border-ink">
              {c.label} <CloseIcon width={12} height={12} />
            </button>
          ))}
          <button onClick={clearAll} className="link-underline ml-2 text-xs">Clear all</button>
        </div>
      )}

      <div className="flex gap-10 pt-8">
        <aside className={`hidden shrink-0 lg:block ${panel ? "w-60" : "w-0 overflow-hidden"} transition-[width] duration-300`} aria-label="Filters">
          <div className="sticky top-[160px] w-60">{filterBody}</div>
        </aside>

        <div className="min-w-0 flex-1">
          {results.length === 0 ? (
            <div className="py-24 text-center">
              <p className="font-serif text-3xl">No styles match these filters.</p>
              <p className="mt-3 text-stone">Try removing a filter, or explore everything we have.</p>
              <div className="mt-8 flex justify-center gap-3">
                <button onClick={clearAll} className="bg-ink px-8 py-3.5 text-[12px] tracking-[0.2em] text-white uppercase">Clear Filters</button>
                <Link href="/collections/all" className="border border-ink px-8 py-3.5 text-[12px] tracking-[0.2em] uppercase">Shop All</Link>
              </div>
            </div>
          ) : (
            <>
              <div className={`grid grid-cols-2 gap-x-3 gap-y-10 md:grid-cols-3 lg:gap-x-6 lg:gap-y-14 ${dense || !panel ? "lg:grid-cols-4" : "lg:grid-cols-3"}`}>
                {results.slice(0, shown).map((p, i) => <ProductCard key={p.id} product={p} priority={i < 4} />)}
              </div>
              {shown < results.length && (
                <div className="mt-16 flex flex-col items-center gap-4">
                  <p className="text-sm text-stone">Showing {shown} of {results.length}</p>
                  <div className="h-px w-48 bg-line"><div className="h-px bg-ink" style={{ width: `${(shown / results.length) * 100}%` }} /></div>
                  <button onClick={() => setShown((v) => v + PAGE)} className="mt-2 border border-ink px-12 py-4 text-[12px] tracking-[0.2em] uppercase transition-colors hover:bg-ink hover:text-white">
                    Load More
                  </button>
                </div>
              )}
            </>
          )}
        </div>
      </div>

      {/* Mobile filter sheet */}
      <div className={`fixed inset-0 z-[60] lg:hidden ${sheet ? "" : "pointer-events-none"}`} aria-hidden={!sheet}>
        <div onClick={() => setSheet(false)} className={`absolute inset-0 bg-black/40 transition-opacity ${sheet ? "opacity-100" : "opacity-0"}`} />
        <div className={`absolute inset-x-0 bottom-0 flex max-h-[88vh] flex-col bg-white transition-transform duration-300 ${sheet ? "translate-y-0" : "translate-y-full"}`}>
          <div className="flex items-center justify-between border-b border-line px-5 py-4">
            <p className="text-[12px] tracking-[0.2em] uppercase">Filter</p>
            <button onClick={() => setSheet(false)} aria-label="Close filters" className="p-1"><CloseIcon /></button>
          </div>
          <div className="flex-1 overflow-y-auto px-5 py-6">{filterBody}</div>
          <div className="grid grid-cols-2 gap-3 border-t border-line p-4">
            <button onClick={clearAll} className="border border-ink py-3.5 text-[12px] tracking-[0.2em] uppercase">Clear</button>
            <button onClick={() => setSheet(false)} className="bg-ink py-3.5 text-[12px] tracking-[0.2em] text-white uppercase">
              Show {results.length}
            </button>
          </div>
        </div>
      </div>
    </section>
  );
}

function Group({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <fieldset>
      <legend className="eyebrow mb-4 text-ink">{title}</legend>
      <div className="space-y-3">{children}</div>
    </fieldset>
  );
}

function Check({ label, checked, onChange }: { label: string; checked: boolean; onChange: () => void }) {
  return (
    <label className="flex cursor-pointer items-center gap-3 text-sm">
      <input type="checkbox" checked={checked} onChange={onChange} className="peer sr-only" />
      <span className="flex h-4 w-4 items-center justify-center border border-ink/40 peer-checked:border-ink peer-checked:bg-ink peer-focus-visible:ring-1 peer-focus-visible:ring-ink">
        {checked && <svg viewBox="0 0 12 12" width="10" height="10" fill="none" stroke="white" strokeWidth="1.8" aria-hidden><path d="m2.5 6 2.5 2.5 4.5-5" /></svg>}
      </span>
      {label}
    </label>
  );
}
