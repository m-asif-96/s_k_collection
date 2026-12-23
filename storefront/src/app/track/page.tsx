import type { Metadata } from "next";
import { InfoLayout } from "@/components/info-layout";
import { site } from "@/lib/format";
import { TrackForm } from "./track-form";

export const metadata: Metadata = { title: "Track Order", description: "Check the status of your S&K Collection order." };

export default function TrackPage() {
  return (
    <InfoLayout eyebrow="Help" title="Track Your Order" intro="Enter your order number and the mobile number you used at checkout." active="/track">
      <div className="max-w-md">
        <TrackForm />
        <p className="mt-8 text-sm text-stone">
          Can&apos;t find your order number? It&apos;s on your confirmation page, or{" "}
          <a href={`https://wa.me/${site.whatsapp}`} target="_blank" rel="noopener noreferrer" className="link-underline text-ink">ask us on WhatsApp</a>.
        </p>
      </div>
    </InfoLayout>
  );
}
