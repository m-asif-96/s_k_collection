// Mirrors AppConstants in the Flutter app.
export const FREE_SHIPPING_THRESHOLD = 5000;
export const STANDARD_SHIPPING_FEE = 250;

export const shippingFor = (subtotal: number) =>
  subtotal === 0 || subtotal >= FREE_SHIPPING_THRESHOLD ? 0 : STANDARD_SHIPPING_FEE;

export const CITIES = [
  "Lahore", "Karachi", "Islamabad", "Rawalpindi", "Faisalabad", "Multan", "Peshawar", "Quetta",
  "Sialkot", "Gujranwala", "Hyderabad", "Bahawalpur", "Sargodha", "Sukkur", "Abbottabad", "Gujrat", "Sahiwal", "Sheikhupura",
];

/** Pakistani mobile: 03XXXXXXXXX or +923XXXXXXXXX (spaces/dashes allowed). */
export const normalizePhone = (raw: string) => {
  const d = raw.replace(/[\s-]/g, "");
  if (/^03\d{9}$/.test(d)) return d;
  if (/^\+?923\d{9}$/.test(d)) return "0" + d.replace(/^\+?92/, "");
  return null;
};

// TODO: placeholder garment measurements (inches) — replace with S&K's real chart.
export const SIZE_CHART = [
  ["XS", "34", "38", "40"],
  ["S", "36", "40", "40"],
  ["M", "38", "42", "41"],
  ["L", "40", "44", "41"],
  ["XL", "42", "46", "42"],
];
