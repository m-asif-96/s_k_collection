import { Hero } from "@/components/home/hero";
import { CategoryMosaic, Editorial, Newsletter, ProductRail, ServiceStrip } from "@/components/home/sections";
import { getCategories, getHero, getProducts } from "@/lib/data";
import { site } from "@/lib/format";

export default async function HomePage() {
  const [hero, categories, products] = await Promise.all([getHero(), getCategories(), getProducts()]);
  const inStockFirst = (a: { stock: number }, b: { stock: number }) => Number(b.stock > 0) - Number(a.stock > 0);
  const newArrivals = products.filter((p) => p.isNewArrival).sort(inStockFirst);
  const bestsellers = products.filter((p) => p.isFeatured).sort(inStockFirst);
  const festive = categories.find((c) => c.slug.includes("festive")) ?? categories[0];

  const jsonLd = {
    "@context": "https://schema.org",
    "@type": "ClothingStore",
    name: site.name,
    url: site.url,
    telephone: site.phone,
    address: { "@type": "PostalAddress", streetAddress: site.city, addressCountry: "PK" },
  };

  return (
    <>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }} />
      <Hero hero={hero} />
      <ProductRail eyebrow="Just Landed" title="New Arrivals" href="/collections/new-arrivals" products={newArrivals.length ? newArrivals : products} />
      <CategoryMosaic categories={categories} />
      {festive && <Editorial image={festive.image} secondary={hero.posterAsset} />}
      <ProductRail eyebrow="Most Loved" title="Bestsellers" href="/collections/bestsellers" products={bestsellers} tone="ivory" />
      <ServiceStrip />
      <Newsletter />
    </>
  );
}
