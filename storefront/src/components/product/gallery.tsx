"use client";

import Image from "next/image";
import { useEffect, useRef, useState } from "react";
import { imgSrc } from "@/lib/format";
import { CloseIcon } from "../icons";

/** Desktop: 2-col editorial stack. Mobile: swipe carousel. Click → fullscreen zoom. */
export function Gallery({ images, name }: { images: string[]; name: string }) {
  const [active, setActive] = useState(0);
  const [zoom, setZoom] = useState<number | null>(null);
  const track = useRef<HTMLDivElement>(null);

  const onScroll = () => {
    const el = track.current;
    if (el) setActive(Math.round(el.scrollLeft / el.clientWidth));
  };

  useEffect(() => {
    if (zoom === null) return;
    document.body.style.overflow = "hidden";
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") setZoom(null);
      if (e.key === "ArrowRight") setZoom((z) => (z === null ? z : (z + 1) % images.length));
      if (e.key === "ArrowLeft") setZoom((z) => (z === null ? z : (z - 1 + images.length) % images.length));
    };
    window.addEventListener("keydown", onKey);
    return () => {
      document.body.style.overflow = "";
      window.removeEventListener("keydown", onKey);
    };
  }, [zoom, images.length]);

  return (
    <>
      {/* Mobile carousel */}
      <div className="relative lg:hidden">
        <div ref={track} onScroll={onScroll} className="no-scrollbar flex snap-x snap-mandatory overflow-x-auto">
          {images.map((src, i) => (
            <button key={src} onClick={() => setZoom(i)} className="relative aspect-[3/4] w-full shrink-0 snap-center bg-sand" aria-label={`Zoom image ${i + 1}`}>
              <Image src={imgSrc(src)} alt={i === 0 ? name : `${name} — view ${i + 1}`} fill priority={i === 0} sizes="100vw" className="object-cover" />
            </button>
          ))}
        </div>
        <div className="absolute inset-x-0 bottom-4 flex justify-center gap-1.5">
          {images.map((_, i) => (
            <span key={i} className={`h-[3px] transition-all ${i === active ? "w-6 bg-ink" : "w-3 bg-ink/30"}`} />
          ))}
        </div>
      </div>

      {/* Desktop stack */}
      <div className="hidden grid-cols-2 gap-2 lg:grid">
        {images.map((src, i) => (
          <button
            key={src}
            onClick={() => setZoom(i)}
            className={`group relative cursor-zoom-in overflow-hidden bg-sand ${i === 0 ? "col-span-2 aspect-[4/5]" : "aspect-[3/4]"}`}
            aria-label={`Zoom image ${i + 1}`}
          >
            <Image src={imgSrc(src)} alt={i === 0 ? name : `${name} — view ${i + 1}`} fill priority={i === 0} sizes={i === 0 ? "60vw" : "30vw"} className="object-cover transition-transform duration-[1200ms] group-hover:scale-[1.03]" />
          </button>
        ))}
      </div>

      {/* Lightbox */}
      {zoom !== null && (
        <div className="fixed inset-0 z-[80] flex flex-col bg-white" role="dialog" aria-modal aria-label="Image zoom">
          <div className="flex items-center justify-between px-5 py-4">
            <span className="text-sm text-stone">{zoom + 1} / {images.length}</span>
            <button onClick={() => setZoom(null)} aria-label="Close zoom" className="p-2"><CloseIcon /></button>
          </div>
          <div className="relative flex-1">
            <Image src={imgSrc(images[zoom])} alt={name} fill sizes="100vw" quality={90} className="object-contain" />
            <button onClick={() => setZoom((zoom - 1 + images.length) % images.length)} className="absolute inset-y-0 left-0 w-1/3" aria-label="Previous image" />
            <button onClick={() => setZoom((zoom + 1) % images.length)} className="absolute inset-y-0 right-0 w-1/3" aria-label="Next image" />
          </div>
          <div className="flex justify-center gap-2 p-4">
            {images.map((src, i) => (
              <button key={src} onClick={() => setZoom(i)} className={`relative h-16 w-12 overflow-hidden border ${i === zoom ? "border-ink" : "border-transparent opacity-60"}`} aria-label={`Show image ${i + 1}`}>
                <Image src={imgSrc(src)} alt="" fill sizes="48px" className="object-cover" />
              </button>
            ))}
          </div>
        </div>
      )}
    </>
  );
}
