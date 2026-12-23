export const formatPKR = (v: number) => `Rs. ${v.toLocaleString("en-PK")}`;

/** Flutter stores bundled images as "assets/…"; uploads will be full URLs. */
export const imgSrc = (path: string) =>
  !path ? "/assets/images/hero_banner.jpg" : /^https?:\/\//.test(path) ? path : `/${path.replace(/^\//, "")}`;

export const discountPercent = (price: number, sale: number | null) =>
  sale && sale < price ? Math.round(((price - sale) / price) * 100) : 0;

// TODO: placeholder photography until real multi-angle shoots are uploaded.
const DUMMY_GALLERY = [
  "assets/images/hero_banner.jpg",
  "assets/images/prod_ivory_lawn.jpg",
  "assets/images/prod_sage_silk.jpg",
  "assets/images/prod_butter_coord.jpg",
  "assets/images/prod_black_velvet.jpg",
];

/** Main image + real gallery, padded with dummy pictures to `count`. */
export function galleryFor(p: { image: string; gallery: string[] }, count = 4) {
  const out = [...new Set([p.image, ...p.gallery].filter(Boolean))];
  for (const d of DUMMY_GALLERY) {
    if (out.length >= count) break;
    if (!out.includes(d)) out.push(d);
  }
  return out;
}

export const site = {
  name: "S&K Collection",
  whatsapp: "923004632968",
  phone: "0300-4632968",
  city: "Ferozepur Road, Lahore",
  address: "Umar Park, Hakim Chowk, Ashiana Road Bank Stop, Ferozepur Road, Lahore",
  managerPhone: "0308-0026786",
  managerWhatsapp: "923080026786",
  url: process.env.NEXT_PUBLIC_SITE_URL ?? "https://skcollection.pk",
};
