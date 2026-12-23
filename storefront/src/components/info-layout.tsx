import Link from "next/link";

const NAV = [
  ["Shipping & Delivery", "/pages/shipping"],
  ["Exchange Policy", "/pages/exchange"],
  ["Size Guide", "/pages/size-guide"],
  ["FAQs", "/pages/faq"],
  ["Track Order", "/track"],
  ["Our Story", "/pages/about"],
  ["Visit Our Store", "/pages/store"],
  ["Contact Us", "/pages/contact"],
];

/** Shared shell for footer/help pages: centred title + side nav. */
export function InfoLayout({ eyebrow, title, intro, active, children }: { eyebrow: string; title: string; intro: string; active: string; children: React.ReactNode }) {
  return (
    <>
      <header className="border-b border-line bg-ivory px-6 py-16 text-center lg:py-24">
        <p className="eyebrow text-stone">{eyebrow}</p>
        <h1 className="mt-4 font-serif text-5xl md:text-6xl">{title}</h1>
        <p className="mx-auto mt-5 max-w-xl text-stone">{intro}</p>
      </header>
      <div className="mx-auto grid max-w-[1200px] gap-12 px-6 py-14 lg:grid-cols-12 lg:py-20">
        <nav aria-label="Help pages" className="no-scrollbar -mx-6 flex gap-2 overflow-x-auto px-6 lg:col-span-3 lg:mx-0 lg:flex-col lg:gap-0 lg:px-0">
          {NAV.map(([label, href]) => (
            <Link
              key={href}
              href={href}
              aria-current={href === active ? "page" : undefined}
              className={`shrink-0 border px-4 py-2 text-sm lg:border-0 lg:border-l-2 lg:py-2.5 ${href === active ? "border-ink text-ink" : "border-line text-stone hover:text-ink"}`}
            >
              {label}
            </Link>
          ))}
        </nav>
        <article className="max-w-2xl lg:col-span-9">{children}</article>
      </div>
    </>
  );
}
