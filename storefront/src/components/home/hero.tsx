import Image from "next/image";
import Link from "next/link";
import { imgSrc } from "@/lib/format";
import type { Hero as HeroData } from "@/lib/types";

export function Hero({ hero }: { hero: HeroData }) {
  return (
    <section className="relative h-[92svh] min-h-[560px] w-full overflow-hidden bg-ink text-white">
      {hero.videoEnabled && hero.videoUrl ? (
        <video
          className="absolute inset-0 h-full w-full object-cover"
          src={hero.videoUrl}
          poster={imgSrc(hero.posterAsset)}
          autoPlay
          muted
          loop
          playsInline
        />
      ) : (
        <Image src={imgSrc(hero.posterAsset)} alt="" fill priority sizes="100vw" className="object-cover" />
      )}
      <div className="absolute inset-0 bg-gradient-to-b from-black/35 via-black/5 to-black/55" />

      <div className="relative mx-auto flex h-full max-w-[1600px] flex-col items-center justify-end px-6 pb-20 text-center lg:pb-28">
        <p className="eyebrow animate-fade-up">{hero.eyebrow}</p>
        <h1 className="animate-fade-up mt-5 font-serif text-[52px] leading-[0.95] font-normal [animation-delay:120ms] md:text-[88px] lg:text-[112px]">
          {hero.title}
        </h1>
        <p className="animate-fade-up mt-6 max-w-md text-[15px] leading-relaxed text-white/85 [animation-delay:240ms]">
          {hero.description}
        </p>
        <div className="animate-fade-up mt-10 flex flex-col gap-3 [animation-delay:360ms] sm:flex-row">
          <Link href="/collections/new-arrivals" className="bg-white px-10 py-4 text-[12px] tracking-[0.22em] text-ink uppercase transition-colors hover:bg-ink hover:text-white">
            {hero.ctaLabel}
          </Link>
          <Link href="/collections/sale" className="border border-white px-10 py-4 text-[12px] tracking-[0.22em] uppercase transition-colors hover:bg-white hover:text-ink">
            Shop Sale
          </Link>
        </div>
      </div>
    </section>
  );
}
