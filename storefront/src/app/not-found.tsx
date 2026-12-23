import Link from "next/link";

export default function NotFound() {
  return (
    <section className="mx-auto flex min-h-[60vh] max-w-xl flex-col items-center justify-center px-6 py-24 text-center">
      <p className="eyebrow text-stone">Coming soon</p>
      <h1 className="mt-4 font-serif text-5xl">This page is being tailored.</h1>
      <p className="mt-4 text-stone">We&apos;re putting the finishing touches on it. In the meantime, explore our latest arrivals.</p>
      <Link href="/" className="mt-10 bg-ink px-10 py-4 text-[12px] tracking-[0.22em] text-white uppercase">Back to Home</Link>
    </section>
  );
}
