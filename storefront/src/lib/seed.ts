// Fallback catalogue, mirrored from the Flutter app's mock repository.
// Used only when Firestore is unreachable or a collection is empty.
import type { Announcement, Category, Hero, Product } from "./types";

const img = {
  ivory: "assets/images/prod_ivory_lawn.jpg",
  sage: "assets/images/prod_sage_silk.jpg",
  black: "assets/images/prod_black_velvet.jpg",
  butter: "assets/images/prod_butter_coord.jpg",
  abayaMidnight: "assets/images/prod_abaya_midnight.jpg",
  abayaOnyx: "assets/images/prod_abaya_onyx.jpg",
  hero: "assets/images/hero_banner.jpg",
};

export const seedAnnouncements: Announcement[] = [
  { id: "a1", message: "Eid & Summer Edit Live — Up to 50% Off Selected Pret", isHot: true },
  { id: "a2", message: "Free Nationwide Delivery on Orders Above Rs. 5,000", isHot: false },
  { id: "a3", message: "Cash on Delivery Across Pakistan • 7-Day Size Exchange", isHot: false },
];

export const seedHero: Hero = {
  eyebrow: "EID & SUMMER EDIT LIVE",
  title: "Up to 50% Off",
  description: "Handpicked lawn, silk and festive ensembles — delivered across Pakistan with Cash on Delivery.",
  ctaLabel: "Shop New Arrivals",
  posterAsset: img.hero,
  videoUrl: "",
  videoEnabled: false,
};

const cat = (
  id: string, name: string, slug: string, image: string, description: string,
  sortOrder: number, isFeatured: boolean,
): Category => ({ id, name, slug, image, description, parentId: null, sortOrder, isFeatured });

export const seedCategories: Category[] = [
  cat("cat-lawn", "Embroidered Lawn", "embroidered-lawn", img.ivory, "Breathable summer lawn 3-piece ensembles with fine threadwork and organza dupattas.", 1, true),
  cat("cat-pret", "Luxury Pret", "luxury-pret", img.butter, "Effortless ready-to-wear silhouettes crafted for daytime brunches and everyday grace.", 2, true),
  cat("cat-silk", "Silk & Formals", "silk-formals", img.sage, "Lustrous raw silk and embroidered formal sets for dinners and intimate gatherings.", 3, true),
  cat("cat-festive", "Festive & Velvet", "festive-velvet", img.black, "Statement heirloom pieces featuring antique gold zardozi and scalloped dupattas.", 4, true),
  cat("cat-abayas", "Modest & Abayas", "modest-abayas", img.abayaMidnight, "Elegant open-front and silk modest abayas finished with hand-placed crystal beading.", 5, false),
];

const SIZES = ["XS", "S", "M", "L", "XL"];

const prod = (p: Omit<Product, "sizes" | "rating" | "reviewCount" | "sku"> & { sku?: string }): Product => ({
  sku: p.sku ?? p.id.toUpperCase(),
  sizes: SIZES,
  rating: 4.9,
  reviewCount: 0,
  ...p,
});

export const seedProducts: Product[] = [
  prod({ id: "p1", name: "Noor Ivory Embroidered Lawn Suit", slug: "noor-ivory-embroidered-lawn-suit", sku: "SK-LWN-101", categoryId: "cat-lawn", categoryName: "Embroidered Lawn", categorySlug: "embroidered-lawn", price: 6850, salePrice: 5490, stock: 18, image: img.ivory, gallery: [img.ivory, img.hero], description: "A timeless ivory cream 3-piece lawn ensemble adorned with delicate champagne-gold floral embroidery.", fabric: "Pure Swiss Lawn • Organza Dupatta", pieces: "3-Piece", isNewArrival: true, isFeatured: false }),
  prod({ id: "p2", name: "Ayla Butter Cream Cotton Co-ord", slug: "ayla-butter-cream-cotton-coord", sku: "SK-PRT-412", categoryId: "cat-pret", categoryName: "Luxury Pret", categorySlug: "luxury-pret", price: 4800, salePrice: 3650, stock: 25, image: img.butter, gallery: [img.butter, img.hero], description: "Breezy butter-cream cotton lawn 2-piece co-ord with tonal botanical prints.", fabric: "Premium Combed Cotton Lawn", pieces: "2-Piece", isNewArrival: true, isFeatured: false }),
  prod({ id: "p3", name: "Sana Onyx Beaded Open Abaya", slug: "sana-onyx-beaded-open-abaya", categoryId: "cat-abayas", categoryName: "Modest & Abayas", categorySlug: "modest-abayas", price: 9200, salePrice: 7450, stock: 14, image: img.abayaOnyx, gallery: [img.abayaOnyx], description: "Flowing jet-black crepe open abaya with a matching inner dress.", fabric: "Korean Nida Crepe • Hand Beadwork", pieces: "2-Piece", isNewArrival: true, isFeatured: false }),
  prod({ id: "p4", name: "Zara Sage Raw Silk Formal Set", slug: "zara-sage-raw-silk-formal-set", categoryId: "cat-silk", categoryName: "Silk & Formals", categorySlug: "silk-formals", price: 11500, salePrice: null, stock: 4, image: img.sage, gallery: [img.sage, img.hero], description: "Refined sage-emerald raw silk kurta with tailored trousers and organza dupatta.", fabric: "Pure Raw Silk • Zari Border Dupatta", pieces: "3-Piece Stitched", isNewArrival: false, isFeatured: true }),
  prod({ id: "p5", name: "Maham Midnight Velvet Ensemble", slug: "maham-midnight-velvet-ensemble", categoryId: "cat-festive", categoryName: "Festive & Velvet", categorySlug: "festive-velvet", price: 18500, salePrice: 14900, stock: 3, image: img.black, gallery: [img.black, img.hero], description: "Jet-black micro velvet with antique gold zardozi embroidery.", fabric: "Micro Velvet 9000 • Organza Dupatta", pieces: "3-Piece Festive", isNewArrival: false, isFeatured: true }),
  prod({ id: "p6", name: "Ayesha Midnight Embroidered Silk Abaya", slug: "ayesha-midnight-embroidered-silk-abaya", categoryId: "cat-abayas", categoryName: "Modest & Abayas", categorySlug: "modest-abayas", price: 10800, salePrice: null, stock: 10, image: img.abayaMidnight, gallery: [img.abayaMidnight], description: "Slate-midnight satin silk wrap abaya with crystal floral appliqué.", fabric: "Soft Satin Silk • Jacquard Panel", pieces: "2-Piece", isNewArrival: false, isFeatured: true }),
];
