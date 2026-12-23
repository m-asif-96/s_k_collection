// Content for the static info pages linked from the footer.
// DRAFT copy: policy details marked "confirm" below should be checked by S&K before launch.
import { site } from "./format";
import { FREE_SHIPPING_THRESHOLD, STANDARD_SHIPPING_FEE } from "./shop";

export type Block =
  | { type: "p"; text: string }
  | { type: "h"; text: string }
  | { type: "list"; items: string[] }
  | { type: "faq"; items: { q: string; a: string }[] };

export type InfoPage = { slug: string; title: string; eyebrow: string; intro: string; blocks: Block[] };

const fee = `Rs. ${STANDARD_SHIPPING_FEE}`;
const free = `Rs. ${FREE_SHIPPING_THRESHOLD.toLocaleString("en-PK")}`;

export const PAGES: InfoPage[] = [
  {
    slug: "shipping",
    eyebrow: "Help",
    title: "Shipping & Delivery",
    intro: "We deliver to every city in Pakistan, with Cash on Delivery available on all orders.",
    blocks: [
      { type: "h", text: "Delivery charges" },
      { type: "list", items: [`Free delivery on orders of ${free} and above.`, `A flat ${fee} delivery charge applies to orders below ${free}.`] },
      { type: "h", text: "Delivery time" },
      { type: "list", items: ["Lahore: 1–2 working days.", "Other major cities: 2–4 working days.", "Remote areas: 4–7 working days."] }, // confirm
      { type: "h", text: "How it works" },
      { type: "p", text: "Once you place an order, our team calls you to confirm the details before dispatch. You will receive your tracking details by SMS or WhatsApp once your parcel is handed to our courier partner." },
      { type: "p", text: "With Cash on Delivery, you can inspect your parcel at the doorstep before paying the rider." },
    ],
  },
  {
    slug: "exchange",
    eyebrow: "Help",
    title: "Exchange Policy",
    intro: "Not quite the right fit? We offer easy size exchanges within 7 days of delivery.",
    blocks: [
      { type: "h", text: "Eligibility" },
      { type: "list", items: ["Exchange requests must be made within 7 days of receiving your order.", "Items must be unworn, unwashed and unaltered, with all original tags attached.", "Sale items and customised or stitched-to-measure pieces are exchangeable for size only."] }, // confirm
      { type: "h", text: "How to request an exchange" },
      { type: "list", items: [`Message us on WhatsApp at ${site.phone} with your order number and the size you need.`, "Our team will arrange the exchange and share the return address.", "Your replacement is dispatched as soon as we receive the original item."] },
      { type: "h", text: "Damaged or incorrect items" },
      { type: "p", text: "If your order arrives damaged or you received the wrong item, please contact us within 48 hours with photos and we will replace it at no extra cost." },
    ],
  },
  {
    slug: "faq",
    eyebrow: "Help",
    title: "Frequently Asked Questions",
    intro: "Quick answers to the questions we hear most. Still need help? We are a WhatsApp message away.",
    blocks: [
      {
        type: "faq",
        items: [
          { q: "Do you offer Cash on Delivery?", a: "Yes. Cash on Delivery is available on every order, anywhere in Pakistan." },
          { q: "How much is delivery?", a: `Delivery is free on orders of ${free} and above. Below that, a flat ${fee} applies.` },
          { q: "How long will my order take?", a: "Most orders arrive in 2–4 working days. Lahore orders usually arrive sooner." },
          { q: "How do I track my order?", a: "Use the Track Order page with your order number and mobile number, or message us on WhatsApp." },
          { q: "Can I exchange my size?", a: "Yes, within 7 days of delivery for unworn items with tags attached. See our Exchange Policy for details." },
          { q: "Are the colours accurate?", a: "We photograph every piece in natural light, but slight variation can occur due to screen settings and dyeing." },
          { q: "How do I find my size?", a: "Check the Size Guide on any product page, or message us your measurements and we will recommend a size." },
          { q: "Can I visit your store?", a: `Yes — we are at ${site.address}.` },
        ],
      },
    ],
  },
  {
    slug: "about",
    eyebrow: "S&K",
    title: "Our Story",
    intro: "Fashion • Style • Quality — the promise behind every S&K piece.",
    blocks: [
      { type: "p", text: "S&K Collection began in Lahore with a simple idea: that every woman deserves clothing that feels special, without the boutique price tag. We handpick fabrics, work closely with skilled artisans, and finish every piece with the kind of detail you notice up close." },
      { type: "p", text: "From breathable embroidered lawn for summer days to heirloom velvet for the wedding season and graceful abayas for everyday modesty, our collections are made for the moments that matter in a woman's life." },
      { type: "h", text: "What we stand for" },
      { type: "list", items: ["Fine fabrics, chosen by hand.", "Neat, durable stitching and finishing.", "Honest prices and Cash on Delivery nationwide.", "Personal service — a real person answers every WhatsApp message."] },
    ],
  },
];

export const getPage = (slug: string) => PAGES.find((p) => p.slug === slug);
