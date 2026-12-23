"use client";

import Image from "next/image";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { useCart } from "@/lib/cart";
import { searchProducts } from "@/lib/search";
import { useWishlist } from "@/lib/wishlist";
import { formatPKR, imgSrc } from "@/lib/format";
import type { Category, Product } from "@/lib/types";
import { BagIcon, ChevronIcon, CloseIcon, HeartIcon, MenuIcon, SearchIcon, UserIcon } from "./icons";

type Props = { categories: Category[]; featured: Product[]; products: Product[] };

export function Header({ categories, featured, products }: Props) {
  const pathname = usePathname();
  const router = useRouter();
  const isHome = pathname === "/";
  const [scrolled, setScrolled] = useState(false);
  const [mega, setMega] = useState(false);
  const [drawer, setDrawer] = useState(false);
  const [search, setSearch] = useState(false);
  const searchRef = useRef<HTMLInputElement>(null);
  const bagCount = useCart().reduce((n, l) => n + l.qty, 0);
  const wishCount = useWishlist().length;
  const [term, setTerm] = useState("");
  const suggestions = term.trim().length > 1 ? searchProducts(products, term).slice(0, 4) : [];

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 40);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  // Close overlays on navigation (reset during render, per React guidance).
  const [lastPath, setLastPath] = useState(pathname);
  if (lastPath !== pathname) {
    setLastPath(pathname);
    setMega(false);
    setDrawer(false);
    setSearch(false);
  }

  useEffect(() => {
    if (search) searchRef.current?.focus();
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && (setSearch(false), setDrawer(false), setMega(false));
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [search]);

  useEffect(() => {
    document.body.style.overflow = drawer || search ? "hidden" : "";
  }, [drawer, search]);

  const solid = !isHome || scrolled || mega;
  const tone = solid ? "text-ink" : "text-white";

  return (
    <>
      <header
        onMouseLeave={() => setMega(false)}
        className={`sticky top-0 z-50 transition-colors duration-300 ${
          solid ? "border-b border-line bg-white/95 backdrop-blur" : "border-b border-transparent bg-transparent"
        } ${isHome ? "-mb-[72px] lg:-mb-[84px]" : ""}`}
      >
        <div className={`mx-auto grid h-[72px] max-w-[1600px] grid-cols-[1fr_auto_1fr] items-center px-4 lg:h-[84px] lg:px-10 ${tone}`}>
          {/* Left: nav (desktop) / menu (mobile) */}
          <div className="flex items-center gap-1">
            <button onClick={() => setDrawer(true)} className="-ml-2 p-2 lg:hidden" aria-label="Open menu">
              <MenuIcon />
            </button>
            <button onClick={() => setSearch(true)} className="p-2 lg:hidden" aria-label="Search">
              <SearchIcon />
            </button>
            <nav className="hidden items-center gap-8 text-[12px] tracking-[0.18em] uppercase lg:flex" aria-label="Main">
              <Link href="/collections/new-arrivals" className="link-underline py-1" onMouseEnter={() => setMega(false)}>
                New In
              </Link>
              <button
                className="link-underline py-1 uppercase"
                onMouseEnter={() => setMega(true)}
                onFocus={() => setMega(true)}
                aria-expanded={mega}
              >
                Shop
              </button>
              {categories.slice(0, 2).map((c) => (
                <Link key={c.id} href={`/collections/${c.slug}`} className="link-underline py-1" onMouseEnter={() => setMega(false)}>
                  {c.name.split(" ").pop()}
                </Link>
              ))}
              <Link href="/collections/sale" className="link-underline py-1 text-sale" onMouseEnter={() => setMega(false)}>
                Sale
              </Link>
            </nav>
          </div>

          {/* Center: wordmark */}
          <Link href="/" className="flex flex-col items-center leading-none" aria-label="S&K Collection home">
            <span className="font-serif text-[28px] font-medium tracking-[0.12em] lg:text-[34px]">S&amp;K</span>
            <span className="mt-1 text-[9px] tracking-[0.5em] opacity-80 lg:text-[10px]">COLLECTION</span>
          </Link>

          {/* Right: actions */}
          <div className="flex items-center justify-end gap-1 lg:gap-2">
            <button onClick={() => setSearch(true)} className="hidden items-center gap-2 p-2 text-[12px] tracking-[0.18em] uppercase lg:flex" aria-label="Search">
              <SearchIcon /> <span className="link-underline">Search</span>
            </button>
            <Link href="/account" className="hidden p-2 lg:block" aria-label="Account">
              <UserIcon />
            </Link>
            <Link href="/wishlist" className="relative hidden p-2 sm:block" aria-label={`Wishlist, ${wishCount} items`}>
              <HeartIcon />
              {wishCount > 0 && (
                <span className={`absolute top-0.5 right-0 flex h-4 min-w-4 items-center justify-center rounded-full px-1 text-[9px] ${solid ? "bg-ink text-white" : "bg-white text-ink"}`}>
                  {wishCount}
                </span>
              )}
            </Link>
            <Link href="/cart" className="relative -mr-2 p-2" aria-label={`Shopping bag, ${bagCount} items`}>
              <BagIcon />
              {bagCount > 0 && (
                <span className={`absolute top-0.5 right-0 flex h-4 min-w-4 items-center justify-center rounded-full px-1 text-[9px] ${solid ? "bg-ink text-white" : "bg-white text-ink"}`}>
                  {bagCount}
                </span>
              )}
            </Link>
          </div>
        </div>

        {/* Mega menu */}
        <div
          className={`absolute inset-x-0 top-full hidden border-b border-line bg-white transition-all duration-300 lg:block ${
            mega ? "visible translate-y-0 opacity-100" : "invisible -translate-y-2 opacity-0"
          }`}
        >
          <div className="mx-auto grid max-w-[1600px] grid-cols-12 gap-10 px-10 py-12">
            <div className="col-span-3">
              <p className="eyebrow mb-6 text-stone">Shop by Category</p>
              <ul className="space-y-3 font-serif text-2xl">
                {categories.map((c) => (
                  <li key={c.id}>
                    <Link href={`/collections/${c.slug}`} className="link-underline" tabIndex={mega ? 0 : -1}>
                      {c.name}
                    </Link>
                  </li>
                ))}
              </ul>
            </div>
            <div className="col-span-2">
              <p className="eyebrow mb-6 text-stone">Discover</p>
              <ul className="space-y-3 text-sm text-ink/80">
                {[["New Arrivals", "new-arrivals"], ["Bestsellers", "bestsellers"], ["Eid Edit", "sale"], ["Unstitched", "embroidered-lawn"], ["Ready to Wear", "luxury-pret"]].map(([label, slug]) => (
                  <li key={label}>
                    <Link href={`/collections/${slug}`} className="link-underline" tabIndex={mega ? 0 : -1}>{label}</Link>
                  </li>
                ))}
              </ul>
            </div>
            <div className="col-span-7 grid grid-cols-2 gap-6">
              {featured.map((p) => (
                <Link key={p.id} href={`/products/${p.slug}`} className="group block" tabIndex={mega ? 0 : -1}>
                  <div className="relative aspect-[4/3] overflow-hidden bg-sand">
                    <Image src={imgSrc(p.image)} alt={p.name} fill sizes="30vw" className="object-cover transition-transform duration-700 group-hover:scale-105" />
                  </div>
                  <p className="mt-3 text-sm">{p.name}</p>
                  <p className="text-sm text-stone">{formatPKR(p.salePrice ?? p.price)}</p>
                </Link>
              ))}
            </div>
          </div>
        </div>
      </header>

      {/* Mobile drawer */}
      <div className={`fixed inset-0 z-[60] lg:hidden ${drawer ? "" : "pointer-events-none"}`} aria-hidden={!drawer}>
        <div onClick={() => setDrawer(false)} className={`absolute inset-0 bg-black/40 transition-opacity ${drawer ? "opacity-100" : "opacity-0"}`} />
        <aside className={`absolute inset-y-0 left-0 flex w-[86%] max-w-sm flex-col bg-white transition-transform duration-300 ${drawer ? "translate-x-0" : "-translate-x-full"}`}>
          <div className="flex h-16 items-center justify-between border-b border-line px-5">
            <span className="font-serif text-2xl tracking-[0.12em]">S&amp;K</span>
            <button onClick={() => setDrawer(false)} aria-label="Close menu" className="p-2"><CloseIcon /></button>
          </div>
          <nav className="flex-1 overflow-y-auto px-5 py-4">
            {[{ name: "New In", slug: "new-arrivals" }, ...categories, { name: "Sale", slug: "sale" }].map((c) => (
              <Link key={c.slug} href={`/collections/${c.slug}`} className={`flex items-center justify-between border-b border-line py-4 font-serif text-xl ${c.slug === "sale" ? "text-sale" : ""}`}>
                {c.name} <ChevronIcon width={16} />
              </Link>
            ))}
          </nav>
          <div className="space-y-3 border-t border-line p-5 text-sm">
            <Link href="/account" className="flex items-center gap-3"><UserIcon width={18} /> My Account</Link>
            <Link href="/wishlist" className="flex items-center gap-3"><HeartIcon width={18} /> Wishlist</Link>
          </div>
        </aside>
      </div>

      {/* Search overlay */}
      <div className={`fixed inset-0 z-[70] bg-white transition-opacity duration-300 ${search ? "opacity-100" : "pointer-events-none opacity-0"}`} aria-hidden={!search}>
        <div className="mx-auto max-w-4xl px-6 pt-8">
          <div className="flex justify-end">
            <button onClick={() => setSearch(false)} aria-label="Close search" className="p-2"><CloseIcon /></button>
          </div>
          <form
            className="mt-10"
            onSubmit={(e) => {
              e.preventDefault();
              const q = new FormData(e.currentTarget).get("q")?.toString().trim();
              if (q) router.push(`/search?q=${encodeURIComponent(q)}`);
            }}
          >
            <label htmlFor="q" className="eyebrow text-stone">What are you looking for?</label>
            <div className="mt-4 flex items-center border-b border-ink pb-3">
              <input ref={searchRef} id="q" name="q" value={term} onChange={(e) => setTerm(e.target.value)} autoComplete="off" placeholder="Lawn, velvet, abaya…" className="w-full bg-transparent font-serif text-3xl outline-none placeholder:text-stone/50 md:text-5xl" />
              <SearchIcon width={28} height={28} />
            </div>
          </form>
          {suggestions.length > 0 && (
            <div className="mt-10">
              <p className="eyebrow mb-5 text-stone">Products</p>
              <ul className="grid grid-cols-2 gap-4 md:grid-cols-4">
                {suggestions.map((p) => (
                  <li key={p.id}>
                    <Link href={`/products/${p.slug}`} className="group block">
                      <div className="relative aspect-[3/4] overflow-hidden bg-sand">
                        <Image src={imgSrc(p.image)} alt={p.name} fill sizes="200px" className="object-cover transition-transform duration-700 group-hover:scale-105" />
                      </div>
                      <p className="mt-2 text-sm leading-snug">{p.name}</p>
                      <p className="text-sm text-stone">{formatPKR(p.salePrice ?? p.price)}</p>
                    </Link>
                  </li>
                ))}
              </ul>
              <Link href={`/search?q=${encodeURIComponent(term.trim())}`} className="link-underline mt-6 inline-block text-[12px] tracking-[0.2em] uppercase">
                See all results for “{term.trim()}”
              </Link>
            </div>
          )}
          {term.trim().length > 1 && !suggestions.length && (
            <p className="mt-10 text-stone">No products found for “{term.trim()}”. Try “lawn”, “velvet” or “abaya”.</p>
          )}
          <p className="eyebrow mt-10 mb-4 text-stone">Popular</p>
          <div className="flex flex-wrap gap-2">
            {categories.map((c) => (
              <Link key={c.id} href={`/collections/${c.slug}`} className="border border-line px-4 py-2 text-sm transition-colors hover:border-ink">
                {c.name}
              </Link>
            ))}
          </div>
        </div>
      </div>
    </>
  );
}
