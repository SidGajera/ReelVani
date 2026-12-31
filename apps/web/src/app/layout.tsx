import type { Metadata, Viewport } from "next";
import {
  Noto_Sans_Devanagari,
  Noto_Sans_Gujarati,
  Nunito,
  Plus_Jakarta_Sans,
} from "next/font/google";
import { MarketingConsentAndTelemetry } from "@/components/marketing/consent-banner";
import { getMarketingMessages } from "@/i18n/marketing";
import { env } from "@/lib/env";
import "./globals.css";

const nunito = Nunito({
  subsets: ["latin"],
  weight: ["600", "700", "800"],
  variable: "--font-nunito",
  display: "swap",
});

const plusJakartaSans = Plus_Jakarta_Sans({
  subsets: ["latin"],
  weight: ["400", "500", "600", "700"],
  variable: "--font-plus-jakarta-sans",
  display: "swap",
});

const notoSansGujarati = Noto_Sans_Gujarati({
  subsets: ["gujarati"],
  weight: ["400", "500", "600", "700"],
  variable: "--font-noto-sans-gujarati",
  display: "swap",
});

const notoSansDevanagari = Noto_Sans_Devanagari({
  subsets: ["devanagari"],
  weight: ["400", "500", "600", "700"],
  variable: "--font-noto-sans-devanagari",
  display: "swap",
});

const t = getMarketingMessages("en");

export const metadata: Metadata = {
  metadataBase: new URL(env.NEXT_PUBLIC_SITE_URL),
  title: {
    default: t.meta.homeTitle,
    template: "%s",
  },
  description: t.meta.homeDescription,
  applicationName: t.brand.name,
  manifest: "/manifest.webmanifest",
  icons: {
    icon: "/brand/icon.svg",
  },
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  themeColor: "#F97316",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="en"
      className={`${nunito.variable} ${plusJakartaSans.variable} ${notoSansGujarati.variable} ${notoSansDevanagari.variable}`}
    >
      <body className="min-h-dvh bg-bg font-body text-ink antialiased">
        {children}
        <MarketingConsentAndTelemetry />
      </body>
    </html>
  );
}
