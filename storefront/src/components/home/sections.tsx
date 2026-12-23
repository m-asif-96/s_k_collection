import Image from "next/image";
import Link from "next/link";
import { imgSrc } from "@/lib/format";
import type { Category, Product } from "@/lib/types";
import { ProductCard } from "../product-card";
import { ArrowIcon, CashIcon, ChatIcon, ReturnIcon, TruckIcon } from "../icons";

function SectionHead({ eyebrow, title, href, cta }: { eyebrow: string; title: string; href?: string; cta?: string }) {
  return (
    <div className="mb-10 flex items-end justify-between gap-6 lg:mb-14">
      <div>
        <p className="eyebrow text-stone">{eyebrow}</p>
        <h2 className="mt-3 font-serif text-4xl leading-none md:text-5xl lg:text-6xl">{title}</h2>
      </div>
      {href && (
        <Link href={href} className="group hidden shrink-0 items-center gap-3 text-[12px] tracking-[0.2em] uppercase md:flex">
          <span className="link-underline">{cta ?? "View All"}</span>
          <ArrowIcon width={16} className="transition-transform group-hover:translate-x-1" />
        </Link>
      )}
    </div>
  );
}

/** Large editorial category tiles: one tall feature + grid. */
export function CategoryMosaic({ categories }: { categories: Category[] }) {
  const [lead, ...rest] = categories;
  if (!lead) return null;
  const tile = (c: Category, cls: string, sizes: string) => (
    <Link key={c.id} href={`/collections/${c.slug}`} className={`group relative block overflow-hidden bg-sand ${cls}`}>
      <Image src={imgSrc(c.image)} alt={c.name} fill sizes={sizes} className="object-cover transition-transform duration-[1200ms] ease-out group-hover:scale-105" />
      <div className="absolute inset-0 bg-gradient-to-t from-black/55 via-black/0 to-black/0" />
      <div className="absolute inset-x-0 bottom-0 p-6 text-white lg:p-8">
        <h3 className="font-serif text-3xl lg:text-4xl">{c.name}</h3>
        <span className="mt-3 inline-flex items-center gap-2 text-[11px] tracking-[0.22em] uppercase">
          <span className="link-underline">Explore</span> <ArrowIcon width={14} />
        </span>
      </div>
    </Link>
  );

  return (
    <section className="mx-auto max-w-[1600px] px-4 py-20 lg:px-10 lg:py-28">
      <SectionHead eyebrow="The Collections" title="Shop by Category" />
      <div className="grid gap-3 md:grid-cols-2 lg:gap-4">
        {tile(lead, "aspect-[3/4] md:aspect-auto md:row-span-2", "(min-width:768px) 50vw, 100vw")}
        <div className="grid grid-cols-2 gap-3 lg:gap-4">
          {rest.slice(0, 4).map((c) => tile(c, "aspect-[3/4]", "(min-width:768px) 25vw, 50vw"))}
        </div>
      </div>
    </section>
  );
}

/** Horizontally scrolling rail on mobile, 4-up grid on desktop. */
export function ProductRail({ eyebrow, title, href, products, tone = "white" }: { eyebrow: string; title: string; href: string; products: Product[]; tone?: "white" | "ivory" }) {
  if (!products.length) return null;
  return (
    <section className={tone === "ivory" ? "bg-ivory" : ""}>
      <div className="mx-auto max-w-[1600px] py-20 lg:px-10 lg:py-28">
        <div className="px-4 lg:px-0">
          <SectionHead eyebrow={eyebrow} title={title} href={href} />
        </div>
        <div className="no-scrollbar flex snap-x snap-mandatory gap-4 overflow-x-auto px-4 lg:grid lg:grid-cols-4 lg:gap-6 lg:overflow-visible lg:px-0">
          {products.slice(0, 8).map((p, i) => (
            <div key={p.id} className="w-[72%] shrink-0 snap-start sm:w-[40%] lg:w-auto">
              <ProductCard product={p} priority={i < 2} />
            </div>
          ))}
        </div>
        <div className="mt-10 px-4 text-center md:hidden">
          <Link href={href} className="inline-block border border-ink px-8 py-3.5 text-[12px] tracking-[0.2em] uppercase">View All</Link>
        </div>
      </div>
    </section>
  );
}

/** Split-screen campaign story. */
export function Editorial({ image, secondary }: { image: string; secondary: string }) {
  return (
    <section className="grid bg-ink text-white lg:grid-cols-2">
      <div className="relative aspect-[4/5] lg:aspect-auto lg:min-h-[760px]">
        <Image src={imgSrc(image)} alt="Festive velvet campaign" fill sizes="(min-width:1024px) 50vw, 100vw" className="object-cover" />
      </div>
      <div className="flex flex-col justify-center px-6 py-20 lg:px-20 xl:px-28">
        <p className="eyebrow text-gold">The Festive Edit</p>
        <h2 className="mt-6 font-serif text-5xl leading-[1.02] md:text-6xl xl:text-7xl">
          Heirloom craft, <em className="text-white/70">made for now.</em>
        </h2>
        <p className="mt-8 max-w-md leading-relaxed text-white/70">
          Antique zardozi, micro velvet and hand-placed beadwork — each piece is finished by artisans in Lahore and
          chosen for the moments you will remember.
        </p>
        <div className="mt-10 flex items-center gap-8">
          <Link href="/collections/festive-velvet" className="bg-white px-10 py-4 text-[12px] tracking-[0.22em] text-ink uppercase transition-colors hover:bg-gold hover:text-white">
            Discover the Edit
          </Link>
        </div>
        <div className="relative mt-16 hidden aspect-[16/9] w-2/3 overflow-hidden lg:block">
          <Image src={imgSrc(secondary)} alt="" fill sizes="30vw" className="object-cover" />
        </div>
      </div>
    </section>
  );
}

export function ServiceStrip() {
  const items = [
    { Icon: TruckIcon, title: "Free Delivery", body: "On orders above Rs. 5,000 nationwide" },
    { Icon: CashIcon, title: "Cash on Delivery", body: "Pay at your doorstep, anywhere in Pakistan" },
    { Icon: ReturnIcon, title: "7-Day Exchange", body: "Easy size exchange, no questions asked" },
    { Icon: ChatIcon, title: "Personal Styling", body: "Chat with us on WhatsApp, 11am – 10pm" },
  ];
  return (
    <section className="border-y border-line">
      <div className="mx-auto grid max-w-[1600px] grid-cols-2 lg:grid-cols-4">
        {items.map(({ Icon, title, body }, i) => (
          <div key={title} className={`flex flex-col items-center px-4 py-10 text-center ${i % 2 ? "" : "border-r border-line"} lg:border-r ${i === 3 ? "lg:border-r-0" : ""} ${i < 2 ? "border-b border-line lg:border-b-0" : ""}`}>
            <Icon width={26} height={26} strokeWidth={1.1} />
            <p className="mt-4 text-[12px] tracking-[0.2em] uppercase">{title}</p>
            <p className="mt-2 max-w-[220px] text-sm text-stone">{body}</p>
          </div>
        ))}
      </div>
    </section>
  );
}

export function Newsletter() {
  return (
    <section className="bg-sand">
      <div className="mx-auto max-w-3xl px-6 py-24 text-center">
        <p className="eyebrow text-stone">The S&amp;K Circle</p>
        <h2 className="mt-4 font-serif text-4xl md:text-5xl">First to know, first to shop.</h2>
        <p className="mx-auto mt-4 max-w-md text-stone">Early access to new drops, private sales and styling notes — straight to your inbox.</p>
        <form className="mx-auto mt-10 flex max-w-lg border-b border-ink" action="/subscribe">
          <label htmlFor="nl-email" className="sr-only">Email address</label>
          <input id="nl-email" type="email" name="email" required placeholder="Your email address" className="w-full bg-transparent py-3 outline-none placeholder:text-stone" />
          <button className="shrink-0 py-3 pl-4 text-[12px] tracking-[0.2em] uppercase">Subscribe</button>
        </form>
      </div>
    </section>
  );
}
