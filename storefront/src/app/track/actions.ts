"use server";

import { readOrder } from "@/lib/orders";
import { normalizePhone } from "@/lib/shop";

/** Only reveals the order page when the mobile number matches the order. */
export async function findOrder(rawNumber: string, rawPhone: string): Promise<{ ok: true; orderNumber: string } | { ok: false; error: string }> {
  const orderNumber = rawNumber.trim().toUpperCase().replace(/\s+/g, "");
  const phone = normalizePhone(rawPhone);
  if (!/^SK-\d{4}-\d{4,6}$/.test(orderNumber)) return { ok: false, error: "Order numbers look like SK-2026-123456." };
  if (!phone) return { ok: false, error: "Enter the mobile number used at checkout." };

  const order = await readOrder(orderNumber);
  if (!order || normalizePhone(order.phone) !== phone) {
    return { ok: false, error: "We couldn't find an order with these details. Please check and try again." };
  }
  return { ok: true, orderNumber };
}
