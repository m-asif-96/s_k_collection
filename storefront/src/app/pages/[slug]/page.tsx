import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { InfoLayout } from "@/components/info-layout";
import { site } from "@/lib/format";
import { getPage, PAGES, type Block } from "@/lib/pages";
import { SIZE_CHART } from "@/lib/shop";

type Props = { params: Promise<{ slug: string }> };

// Pages with bespoke layouts alongside the content-driven ones.
const SPECIAL = {
  "size-guide": { eyebrow: "Help", title: "Size Guide", intro: "Find your perfect fit. All measurements are garment measurements in inches." },
  store: { eyebrow: "S&K", title: "Visit Our Store", intro: "Experience our fabrics in person at our Lahore store." },
  contact: { eyebrow: "S&K", title: "Contact Us", intro: "We'd love to help — with sizing, orders or styling advice." },
} as const;
type SpecialSlug = keyof typeof SPECIAL;

export function generateStaticParams() {
  return [...PAGES.map((p) => p.slug), ...Object.keys(SPECIAL)].map((slug) => ({ slug }));
}

function meta(slug: string) {
  return getPage(slug) ?? (slug in SPECIAL ? SPECIAL[slug as SpecialSlug] : undefined);
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const m = meta((await params).slug);
  return m ? { title: m.title, description: m.intro } : {};
}

export default async function InfoPage({ params }: Props) {
  const { slug } = await params;
  const m = meta(slug);
  if (!m) notFound();
  const page = getPage(slug);

  return (
    <InfoLayout eyebrow={m.eyebrow} title={m.title} intro={m.intro} active={`/pages/${slug}`}>
      {page ? page.blocks.map((b, i) => <BlockView key={i} block={b} />) : <Special slug={slug as SpecialSlug} />}
    </InfoLayout>
  );
}

function BlockView({ block: b }: { block: Block }) {
  switch (b.type) {
    case "h":
      return <h2 className="mt-12 mb-4 font-serif text-3xl first:mt-0">{b.text}</h2>;
    case "p":
      return <p className="mb-5 leading-relaxed text-ink/80">{b.text}</p>;
    case "list":
      return (
        <ul className="mb-5 space-y-3">
          {b.items.map((t) => (
            <li key={t} className="flex gap-3 leading-relaxed text-ink/80"><span className="mt-2.5 h-1 w-1 shrink-0 bg-gold" />{t}</li>
          ))}
        </ul>
      );
    case "faq":
      return (
        <div className="border-t border-line">
          {b.items.map((f) => (
            <details key={f.q} className="group border-b border-line">
              <summary className="flex cursor-pointer list-none items-center justify-between gap-6 py-5 text-[15px]">
                {f.q}
                <span className="text-xl transition-transform group-open:rotate-45">+</span>
              </summary>
              <p className="pb-6 leading-relaxed text-ink/75">{f.a}</p>
            </details>
          ))}
        </div>
      );
  }
}

const wa = (n: string, text = "Assalam o Alaikum! I have a question.") => `https://wa.me/${n}?text=${encodeURIComponent(text)}`;
const MAPS = `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(`S&K Collection, ${site.address}`)}`;

function Special({ slug }: { slug: SpecialSlug }) {
  if (slug === "size-guide") {
    return (
      <>
        <table className="w-full text-left text-sm">
          <thead className="eyebrow text-stone">
            <tr className="border-b border-ink"><th className="py-4">Size</th><th>Bust</th><th>Hip</th><th>Shirt Length</th></tr>
          </thead>
          <tbody>
            {SIZE_CHART.map((r) => (
              <tr key={r[0]} className="border-b border-line">{r.map((c, i) => <td key={i} className={`py-4 ${i === 0 ? "font-medium" : ""}`}>{c}</td>)}</tr>
            ))}
          </tbody>
        </table>
        <h2 className="mt-12 mb-4 font-serif text-3xl">How to measure</h2>
        <ul className="space-y-3 text-ink/80">
          <li><strong className="font-medium text-ink">Bust:</strong> around the fullest part of your chest, keeping the tape level.</li>
          <li><strong className="font-medium text-ink">Hip:</strong> around the fullest part of your hips.</li>
          <li><strong className="font-medium text-ink">Length:</strong> from the highest point of the shoulder down to the hem.</li>
        </ul>
        <p className="mt-8 bg-ivory p-5 text-sm">
          Between sizes? We recommend sizing up. Or <a href={wa(site.whatsapp, "Hi! Can you help me choose a size?")} className="link-underline font-medium">send us your measurements on WhatsApp</a> and we will recommend one.
        </p>
      </>
    );
  }

  const contacts = (
    <div className="grid gap-4 sm:grid-cols-2">
      {[
        { who: "Orders & Styling", phone: site.phone, wa: site.whatsapp },
        { who: "Store Manager", phone: site.managerPhone, wa: site.managerWhatsapp },
      ].map((c) => (
        <div key={c.who} className="border border-line p-6">
          <p className="eyebrow text-stone">{c.who}</p>
          <p className="mt-3 font-serif text-3xl">{c.phone}</p>
          <div className="mt-5 flex gap-2">
            <a href={wa(c.wa)} target="_blank" rel="noopener noreferrer" className="flex-1 bg-ink py-3 text-center text-[11px] tracking-[0.2em] text-white uppercase">WhatsApp</a>
            <a href={`tel:${c.phone.replace(/-/g, "")}`} className="flex-1 border border-ink py-3 text-center text-[11px] tracking-[0.2em] uppercase">Call</a>
          </div>
        </div>
      ))}
    </div>
  );

  const visit = (
    <div className="border border-line p-6">
      <p className="eyebrow text-stone">Address</p>
      <p className="mt-3 font-serif text-2xl leading-snug">{site.address}</p>
      <a href={MAPS} target="_blank" rel="noopener noreferrer" className="link-underline mt-5 inline-block text-[12px] tracking-[0.2em] uppercase">Get Directions →</a>
    </div>
  );

  return slug === "contact" ? (
    <div className="space-y-6">
      {contacts}
      {visit}
      <p className="text-sm text-stone">We reply to WhatsApp messages every day, usually within the hour during store hours.</p>
    </div>
  ) : (
    <div className="space-y-6">
      {visit}
      <p className="leading-relaxed text-ink/80">
        Visit us to see and feel our fabrics, try on ready-to-wear pieces and get personal styling advice. Call ahead and we will keep your favourite pieces ready.
      </p>
      {contacts}
    </div>
  );
}
