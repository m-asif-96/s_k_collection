import type { Metadata, Viewport } from "next";
import { Cormorant_Garamond, Jost } from "next/font/google";
import { AnnouncementBar } from "@/components/announcement-bar";
import { Header } from "@/components/header";
import { Footer } from "@/components/footer";
import { getAnnouncements, getCategories, getProducts } from "@/lib/data";
import { site } from "@/lib/format";
import "./globals.css";

const display = Cormorant_Garamond({
  subsets: ["latin"],
  weight: ["400", "500", "600"],
  style: ["normal", "italic"],
  variable: "--font-display",
});
const body = Jost({ subsets: ["latin"], variable: "--font-body" });

export const metadata: Metadata = {
  metadataBase: new URL(site.url),
  title: {
    default: "S&K Collection — Luxury Lawn, Pret & Formals | Pakistan",
    template: "%s | S&K Collection",
  },
  description:
    "Shop luxury embroidered lawn, pret, silk formals, festive velvet and abayas. Cash on Delivery and free nationwide shipping across Pakistan.",
  openGraph: {
    type: "website",
    siteName: site.name,
    locale: "en_PK",
    images: ["/assets/images/hero_banner.jpg"],
  },
  icons: { icon: "/favicon.ico" },
};

export const viewport: Viewport = { themeColor: "#141210" };

export default async function RootLayout({ children }: { children: React.ReactNode }) {
  const [announcements, categories, products] = await Promise.all([
    getAnnouncements(),
    getCategories(),
    getProducts(),
  ]);

  return (
    <html lang="en" className={`${display.variable} ${body.variable}`}>
      <body className="min-h-screen">
        <AnnouncementBar items={announcements} />
        <Header categories={categories} featured={products.filter((p) => p.isNewArrival).slice(0, 2)} products={products} />
        <main>{children}</main>
        <Footer categories={categories} />
      </body>
    </html>
  );
}
