import Link from "next/link";
import { site } from "@/lib/format";
import type { Category } from "@/lib/types";

export async function Footer({ categories }: { categories: Category[] }) {
  "use cache";
  const cols: { title: string; links: [string, string][] }[] = [
    { title: "Shop", links: [["New Arrivals", "/collections/new-arrivals"], ...categories.map((c): [string, string] => [c.name, `/collections/${c.slug}`]), ["Sale", "/collections/sale"]] },
    { title: "Help", links: [["Track Order", "/track"], ["Shipping & Delivery", "/pages/shipping"], ["Exchange Policy", "/pages/exchange"], ["Size Guide", "/pages/size-guide"], ["FAQs", "/pages/faq"]] },
    { title: "S&K", links: [["Our Story", "/pages/about"], ["Visit Our Store", "/pages/store"], ["Contact Us", "/pages/contact"]] },
  ];

  return (
    <footer className="bg-ink text-white/80">
      <div className="mx-auto grid max-w-[1600px] gap-12 px-6 py-20 md:grid-cols-2 lg:grid-cols-12 lg:px-10">
        <div className="lg:col-span-4">
          <p className="font-serif text-4xl tracking-[0.12em] text-white">S&amp;K</p>
          <p className="mt-1 text-[10px] tracking-[0.5em]">COLLECTION</p>
          <p className="mt-6 max-w-xs text-sm leading-relaxed text-white/60">
            Fashion • Style • Quality. Handpicked lawn, pret and formals, delivered across Pakistan.
          </p>
          <div className="mt-6 space-y-1 text-sm">
            <p className="max-w-xs">{site.address}</p>
            <a href={`https://wa.me/${site.whatsapp}`} className="link-underline">WhatsApp {site.phone}</a>
          </div>
        </div>
        {cols.map((c) => (
          <div key={c.title} className="lg:col-span-2">
            <p className="eyebrow mb-5 text-white">{c.title}</p>
            <ul className="space-y-3 text-sm">
              {c.links.map(([label, href]) => (
                <li key={label}><Link href={href} className="link-underline hover:text-white">{label}</Link></li>
              ))}
            </ul>
          </div>
        ))}
        <div className="lg:col-span-2">
          <p className="eyebrow mb-5 text-white">Follow</p>
          <ul className="space-y-3 text-sm">
            <li><a href="#" className="link-underline hover:text-white">Instagram</a></li>
            <li><a href="#" className="link-underline hover:text-white">Facebook</a></li>
            <li><a href="#" className="link-underline hover:text-white">TikTok</a></li>
          </ul>
        </div>
      </div>
      <div className="border-t border-white/10">
        <div className="mx-auto flex max-w-[1600px] flex-col gap-2 px-6 py-6 text-xs text-white/50 md:flex-row md:justify-between lg:px-10">
          <p>© {new Date().getFullYear()} S&amp;K Collection. All rights reserved.</p>
          <p>Cash on Delivery • Free shipping over Rs. 5,000 • 7-day exchange</p>
        </div>
      </div>
    </footer>
  );
}
