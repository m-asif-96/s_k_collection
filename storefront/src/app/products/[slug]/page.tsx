import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ProductRail } from "@/components/home/sections";
import { BuyBox } from "@/components/product/buy-box";
import { Gallery } from "@/components/product/gallery";
import { RecentlyViewed } from "@/components/product/recently-viewed";
import { getProducts } from "@/lib/data";
import { galleryFor, imgSrc, site } from "@/lib/format";

type Props = { params: Promise<{ slug: string }> };

export async function generateStaticParams() {
  return (await getProducts()).map((p) => ({ slug: p.slug }));
}

async function load(slug: string) {
  const products = await getProducts();
  return { products, product: products.find((p) => p.slug === slug) };
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { product: p } = await load((await params).slug);
  if (!p) return {};
  const description = p.description.slice(0, 155);
  return {
    title: p.name,
    description,
    alternates: { canonical: `/products/${p.slug}` },
    openGraph: { title: p.name, description, images: [imgSrc(p.image)] },
  };
}

export default async function ProductPage({ params }: Props) {
  const { slug } = await params;
  const { products, product: p } = await load(slug);
  if (!p) notFound();

  const images = galleryFor(p);
  const sameCategory = products.filter((x) => x.id !== p.id && x.categoryId === p.categoryId);
  const related = [...sameCategory, ...products.filter((x) => x.id !== p.id && x.categoryId !== p.categoryId)].slice(0, 4);

  const details = [
    { title: "Description", body: p.description, open: true },
    { title: "Fabric & Pieces", body: [p.pieces, p.fabric].filter(Boolean).join(" — ") || "Details coming soon." },
    { title: "Care", body: "Dry clean recommended. Iron on reverse at low heat. Store embellished pieces folded in muslin." },
    { title: "Delivery & Exchange", body: "Free nationwide delivery over Rs. 5,000, typically in 2–4 working days. Cash on Delivery available. Unworn items with tags can be exchanged within 7 days." },
  ];

  const jsonLd = {
    "@context": "https://schema.org",
    "@type": "Product",
    name: p.name,
    sku: p.sku,
    description: p.description,
    image: images.map((i) => new URL(imgSrc(i), site.url).toString()),
    brand: { "@type": "Brand", name: site.name },
    offers: {
      "@type": "Offer",
      priceCurrency: "PKR",
      price: p.salePrice ?? p.price,
      availability: p.stock > 0 ? "https://schema.org/InStock" : "https://schema.org/OutOfStock",
      url: `${site.url}/products/${p.slug}`,
    },
  };

  return (
    <>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }} />

      <nav aria-label="Breadcrumb" className="mx-auto hidden max-w-[1600px] px-10 py-5 text-[11px] tracking-[0.2em] text-stone uppercase lg:block">
        <Link href="/" className="link-underline">Home</Link>
        <span className="mx-2">/</span>
        <Link href={`/collections/${p.categorySlug}`} className="link-underline">{p.categoryName}</Link>
        <span className="mx-2">/</span>
        <span aria-current="page" className="text-ink">{p.name}</span>
      </nav>

      <div className="mx-auto max-w-[1600px] lg:grid lg:grid-cols-12 lg:gap-14 lg:px-10">
        <div className="lg:col-span-7">
          <Gallery images={images} name={p.name} />
        </div>
        <div className="px-4 pt-8 lg:col-span-5 lg:px-0 lg:pt-0">
          <div className="lg:sticky lg:top-[110px]">
            <BuyBox product={p} />
            <div className="mt-6">
              {details.map((d) => (
                <details key={d.title} open={d.open} className="group border-b border-line">
                  <summary className="flex cursor-pointer list-none items-center justify-between py-5 text-[12px] tracking-[0.2em] uppercase">
                    {d.title}
                    <span className="text-lg transition-transform group-open:rotate-45">+</span>
                  </summary>
                  <p className="pb-6 text-sm leading-relaxed text-ink/80">{d.body}</p>
                </details>
              ))}
            </div>
          </div>
        </div>
      </div>

      <div className="mt-12">
        <ProductRail eyebrow="Complete the Look" title="You May Also Like" href={`/collections/${p.categorySlug}`} products={related} />
      </div>
      <RecentlyViewed products={products} exclude={p.slug} />
    </>
  );
}
