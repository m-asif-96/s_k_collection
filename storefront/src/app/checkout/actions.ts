"use server";

import { getProducts } from "@/lib/data";
import { normalizePhone, shippingFor } from "@/lib/shop";
import { writeOrder } from "@/lib/orders";

export type CheckoutInput = {
  name: string;
  email: string;
  phone: string;
  address: string;
  city: string;
  notes: string;
  items: { productId: string; size: string; qty: number }[];
};

export type CheckoutResult =
  | { ok: true; orderNumber: string }
  | { ok: false; error: string; fields?: Partial<Record<"name" | "email" | "phone" | "address" | "city", string>> };

export async function placeOrder(input: CheckoutInput): Promise<CheckoutResult> {
  // Validate customer details.
  const fields: NonNullable<Extract<CheckoutResult, { ok: false }>["fields"]> = {};
  const name = input.name?.trim() ?? "";
  const email = input.email?.trim() ?? "";
  const address = input.address?.trim() ?? "";
  const city = input.city?.trim() ?? "";
  const phone = normalizePhone(input.phone ?? "");
  if (name.length < 3) fields.name = "Please enter your full name.";
  if (!phone) fields.phone = "Enter a valid mobile number, e.g. 0300 1234567.";
  if (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) fields.email = "Enter a valid email address.";
  if (address.length < 10) fields.address = "Please enter your complete address.";
  if (city.length < 2) fields.city = "Please enter your city.";
  if (Object.keys(fields).length) return { ok: false, error: "Please check the highlighted fields.", fields };

  // Re-price every line from the catalogue — never trust client prices.
  if (!Array.isArray(input.items) || !input.items.length) return { ok: false, error: "Your bag is empty." };
  const catalogue = await getProducts();
  const items = [];
  for (const line of input.items.slice(0, 50)) {
    const p = catalogue.find((x) => x.id === line.productId);
    const qty = Math.floor(Number(line.qty));
    if (!p) return { ok: false, error: "An item in your bag is no longer available. Please review your bag." };
    if (!(qty >= 1 && qty <= 20)) return { ok: false, error: "Invalid quantity in your bag." };
    if (p.stock < qty) return { ok: false, error: `Sorry, only ${p.stock} of “${p.name}” left in stock.` };
    if (p.sizes.length && !p.sizes.includes(line.size)) return { ok: false, error: `Please choose a valid size for “${p.name}”.` };
    items.push({ product_id: p.id, name_snapshot: p.name, image_snapshot: p.image, price_snapshot: p.salePrice ?? p.price, qty, size: line.size });
  }
  const subtotal = items.reduce((n, i) => n + i.price_snapshot * i.qty, 0);
  const shipping = shippingFor(subtotal);

  const order = {
    customer_name: name,
    email,
    phone,
    address,
    city,
    payment_method: "cod",
    status: "confirmed",
    payment_status: "cod_pending",
    subtotal,
    shipping_fee: shipping,
    total: subtotal + shipping,
    items,
    created_at: new Date().toISOString(),
    notes: (input.notes ?? "").trim().slice(0, 500),
    purchase_popup_consent: false,
    source: "web",
  };

  const orderNumber = await writeOrder(order);
  if (!orderNumber) return { ok: false, error: "We couldn't place your order right now. Please try again or order on WhatsApp." };
  return { ok: true, orderNumber };
}
