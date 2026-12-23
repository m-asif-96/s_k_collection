import type { Product } from "./types";

// Shoppers in Pakistan search with local terms; map them onto catalogue words.
const SYNONYMS: Record<string, string[]> = {
  unstitched: ["lawn"],
  stitched: ["pret", "stitched"],
  "ready to wear": ["pret"],
  rtw: ["pret"],
  formal: ["silk", "formal", "velvet"],
  wedding: ["festive", "velvet", "formal"],
  shadi: ["festive", "velvet", "formal"],
  eid: ["festive", "lawn", "pret"],
  abaya: ["abaya"],
  burqa: ["abaya"],
  kurta: ["kurta", "pret"],
  suit: ["suit", "piece"],
  black: ["black", "onyx", "midnight"],
  white: ["ivory", "white", "cream"],
  green: ["sage", "emerald", "green"],
  yellow: ["butter", "yellow"],
};

const norm = (s: string) => s.toLowerCase().normalize("NFKD").replace(/[^\p{L}\p{N}\s]/gu, " ").replace(/\s+/g, " ").trim();

/** Ranked search: every query term (or one of its synonyms) must match somewhere. */
export function searchProducts(products: Product[], query: string): Product[] {
  const q = norm(query);
  if (!q) return [];
  const phrases = Object.keys(SYNONYMS).filter((k) => k.includes(" ") && q.includes(k));
  let rest = q;
  phrases.forEach((p) => (rest = rest.replace(p, " ")));
  const terms = [...phrases, ...rest.split(" ").filter((t) => t.length > 1)];
  if (!terms.length) return [];

  const scored = products.map((p) => {
    const name = norm(p.name);
    const cat = norm(p.categoryName);
    const body = norm(`${p.fabric} ${p.pieces} ${p.description} ${p.sku}`);
    let score = 0;
    for (const t of terms) {
      const variants = [t, ...(SYNONYMS[t] ?? [])];
      // Allow simple plurals: "abayas" → "abaya".
      if (t.endsWith("s") && t.length > 3) variants.push(t.slice(0, -1));
      let best = 0;
      for (const v of variants) {
        if (name.split(" ").some((w) => w.startsWith(v))) best = Math.max(best, 10);
        else if (name.includes(v)) best = Math.max(best, 6);
        else if (cat.includes(v)) best = Math.max(best, 5);
        else if (body.includes(v)) best = Math.max(best, 2);
      }
      if (!best) return { p, score: 0 };
      score += best;
    }
    if (p.stock > 0) score += 1;
    return { p, score };
  });

  return scored.filter((s) => s.score > 0).sort((a, b) => b.score - a.score).map((s) => s.p);
}
