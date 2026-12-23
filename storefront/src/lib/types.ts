export type Category = {
  id: string;
  name: string;
  slug: string;
  image: string;
  description: string;
  parentId: string | null;
  sortOrder: number;
  isFeatured: boolean;
};

export type Product = {
  id: string;
  name: string;
  slug: string;
  sku: string;
  categoryId: string;
  categoryName: string;
  categorySlug: string;
  price: number;
  salePrice: number | null;
  stock: number;
  image: string;
  gallery: string[];
  description: string;
  fabric: string;
  sizes: string[];
  isNewArrival: boolean;
  isFeatured: boolean;
  rating: number;
  reviewCount: number;
  pieces: string;
};

export type Announcement = { id: string; message: string; isHot: boolean };

export type Hero = {
  eyebrow: string;
  title: string;
  description: string;
  ctaLabel: string;
  posterAsset: string;
  videoUrl: string;
  videoEnabled: boolean;
};
