export const formatPKR = (v: number) => `Rs. ${v.toLocaleString("en-PK")}`;

/** Flutter stores bundled images as "assets/…"; uploads will be full URLs. */
export const imgSrc = (path: string) =>
  !path ? "/assets/images/hero_banner.jpg" : /^https?:\/\//.test(path) ? path : `/${path.replace(/^\//, "")}`;

export const discountPercent = (price: number, sale: number | null) =>
  sale && sale < price ? Math.round(((price - sale) / price) * 100) : 0;

export const site = {
  name: "S&K Collection",
  whatsapp: "923004632968",
  phone: "0300-4632968",
  city: "Ferozepur Road, Lahore",
  url: process.env.NEXT_PUBLIC_SITE_URL ?? "https://skcollection.pk",
};
