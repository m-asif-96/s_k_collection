import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";
import { CollectionBrowser, CollectionBrowserWithParams } from "@/components/collection/browser";
import { collectionSlugs, resolveCollection } from "@/lib/collections";
import { getCategories, getProducts } from "@/lib/data";
import { imgSrc } from "@/lib/format";

type Props = { params: Promise<{ slug: string }> };

export async function generateStaticParams() {
  return collectionSlugs(await getCategories()).map((slug) => ({ slug }));
}

async function load(slug: string) {
  const [categories, products] = await Promise.all([getCategories(), getProducts()]);
  return { categories, collection: resolveCollection(slug, categories, products) };
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { slug } = await params;
  const { collection } = await load(slug);
  if (!collection) return {};
  return {
    title: collection.title,
    description: collection.description,
    alternates: { canonical: `/collections/${slug}` },
    openGraph: { title: collection.title, description: collection.description, images: collection.image ? [imgSrc(collection.image)] : undefined },
  };
}

export default async function CollectionPage({ params }: Props) {
  const { slug } = await params;
  const { categories, collection } = await load(slug);
  if (!collection) notFound();

  const browserProps = {
    products: collection.products,
    categories: collection.showCategoryFilter ? categories : [],
  };

  return (
    <>
      {collection.image ? (
        <section className="relative h-[42vh] min-h-[320px] overflow-hidden bg-ink text-white">
          <Image src={imgSrc(collection.image)} alt="" fill priority sizes="100vw" className="object-cover object-[center_30%]" />
          <div className="absolute inset-0 bg-black/35" />
          <div className="relative mx-auto flex h-full max-w-[1600px] flex-col items-center justify-center px-6 text-center">
            <Breadcrumb title={collection.title} light />
            <h1 className="mt-4 font-serif text-5xl md:text-7xl">{collection.title}</h1>
            <p className="mt-4 max-w-lg text-white/85">{collection.description}</p>
          </div>
        </section>
      ) : (
        <section className="mx-auto max-w-[1600px] px-4 pt-12 pb-6 text-center lg:px-10 lg:pt-16">
          <Breadcrumb title={collection.title} />
          <h1 className={`mt-4 font-serif text-5xl md:text-7xl ${slug === "sale" ? "text-sale" : ""}`}>{collection.title}</h1>
          <p className="mx-auto mt-4 max-w-lg text-stone">{collection.description}</p>
        </section>
      )}

      <Suspense fallback={<CollectionBrowser {...browserProps} query={null} />}>
        <CollectionBrowserWithParams {...browserProps} />
      </Suspense>
    </>
  );
}

function Breadcrumb({ title, light = false }: { title: string; light?: boolean }) {
  return (
    <nav aria-label="Breadcrumb" className={`text-[11px] tracking-[0.2em] uppercase ${light ? "text-white/75" : "text-stone"}`}>
      <Link href="/" className="link-underline">Home</Link>
      <span className="mx-2">/</span>
      <span aria-current="page">{title}</span>
    </nav>
  );
}
