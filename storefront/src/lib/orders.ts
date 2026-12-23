import "server-only";

const PROJECT = process.env.FIREBASE_PROJECT_ID ?? "sk-collection-pk";
const API_KEY = process.env.FIREBASE_API_KEY ?? "AIzaSyDifPVdzqBR8WQz3HGxpEC4kN8puwhtHjk";
const BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;

type Json = string | number | boolean | null | Json[] | { [k: string]: Json };

function encode(v: Json): Record<string, unknown> {
  if (v === null) return { nullValue: null };
  if (typeof v === "string") return { stringValue: v };
  if (typeof v === "boolean") return { booleanValue: v };
  if (typeof v === "number") return Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(encode) } };
  return { mapValue: { fields: Object.fromEntries(Object.entries(v).map(([k, x]) => [k, encode(x)])) } };
}

function decode(v: Record<string, unknown>): Json {
  if ("stringValue" in v) return v.stringValue as string;
  if ("integerValue" in v) return Number(v.integerValue);
  if ("doubleValue" in v) return v.doubleValue as number;
  if ("booleanValue" in v) return v.booleanValue as boolean;
  if ("arrayValue" in v) return ((v.arrayValue as { values?: Record<string, unknown>[] }).values ?? []).map(decode);
  if ("mapValue" in v) {
    const f = (v.mapValue as { fields?: Record<string, Record<string, unknown>> }).fields ?? {};
    return Object.fromEntries(Object.entries(f).map(([k, x]) => [k, decode(x)]));
  }
  return null;
}

/**
 * Creates orders/{orderNumber}. Uses createDocument so an existing number is
 * never overwritten (409 → retry with a new number). Same "SK-YYYY-NNNN"
 * shape the Flutter admin already understands, with 6 digits to avoid clashes.
 */
export async function writeOrder(order: { [k: string]: Json }): Promise<string | null> {
  const year = new Date().getFullYear();
  for (let attempt = 0; attempt < 4; attempt++) {
    const orderNumber = `SK-${year}-${100000 + Math.floor(Math.random() * 900000)}`;
    const body = { fields: (encode({ ...order, order_number: orderNumber }) as { mapValue: { fields: unknown } }).mapValue.fields };
    try {
      const res = await fetch(`${BASE}/orders?documentId=${orderNumber}&key=${API_KEY}`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(body),
        cache: "no-store",
      });
      if (res.ok) return orderNumber;
      if (res.status !== 409) {
        console.error("Order write failed", res.status, await res.text());
        return null;
      }
    } catch (e) {
      console.error("Order write error", e);
      return null;
    }
  }
  return null;
}

export type OrderView = {
  orderNumber: string;
  customerName: string;
  city: string;
  phone: string;
  status: string;
  subtotal: number;
  shippingFee: number;
  total: number;
  createdAt: string;
  items: { name: string; image: string; price: number; qty: number; size: string }[];
};

export async function readOrder(orderNumber: string): Promise<OrderView | null> {
  if (!/^SK-\d{4}-\d{4,6}$/.test(orderNumber)) return null;
  const res = await fetch(`${BASE}/orders/${orderNumber}?key=${API_KEY}`, { cache: "no-store" }).catch(() => null);
  if (!res?.ok) return null;
  const doc = (await res.json()) as { fields?: Record<string, Record<string, unknown>> };
  const j = decode({ mapValue: { fields: doc.fields } }) as Record<string, Json>;
  const items = (Array.isArray(j.items) ? j.items : []) as Record<string, Json>[];
  return {
    orderNumber,
    customerName: String(j.customer_name ?? ""),
    city: String(j.city ?? ""),
    phone: String(j.phone ?? ""),
    status: String(j.status ?? "confirmed"),
    subtotal: Number(j.subtotal ?? 0),
    shippingFee: Number(j.shipping_fee ?? 0),
    total: Number(j.total ?? 0),
    createdAt: String(j.created_at ?? ""),
    items: items.map((i) => ({
      name: String(i.name_snapshot ?? ""),
      image: String(i.image_snapshot ?? ""),
      price: Number(i.price_snapshot ?? 0),
      qty: Number(i.qty ?? 1),
      size: String(i.size ?? ""),
    })),
  };
}
