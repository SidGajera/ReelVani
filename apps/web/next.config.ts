import type { NextConfig } from "next";

const apiOrigin = (() => {
  const raw = process.env.NEXT_PUBLIC_API_URL ?? "";
  try {
    return raw ? new URL(raw).origin : "";
  } catch {
    return "";
  }
})();

const mediaOrigin = (() => {
  const raw = process.env.NEXT_PUBLIC_MEDIA_BASE_URL ?? "";
  try {
    return raw ? new URL(raw).origin : "";
  } catch {
    return "";
  }
})();

const pixelEnabled = Boolean((process.env.NEXT_PUBLIC_META_PIXEL_ID ?? "").trim());

const connectSrc = [
  "'self'",
  apiOrigin,
  mediaOrigin,
  pixelEnabled ? "https://www.facebook.com https://connect.facebook.net" : "",
]
  .filter(Boolean)
  .join(" ");

const scriptSrc = [
  "'self'",
  "'unsafe-inline'",
  pixelEnabled ? "https://connect.facebook.net" : "",
]
  .filter(Boolean)
  .join(" ");

const imgSrc = [
  "'self'",
  "data:",
  "blob:",
  mediaOrigin,
  pixelEnabled ? "https://www.facebook.com" : "",
]
  .filter(Boolean)
  .join(" ");

const csp = [
  "default-src 'self'",
  `script-src ${scriptSrc}`,
  "style-src 'self' 'unsafe-inline'",
  `img-src ${imgSrc}`,
  `media-src 'self' blob: ${mediaOrigin}`.trim(),
  `connect-src ${connectSrc}`,
  "font-src 'self' data:",
  "frame-ancestors 'none'",
  "base-uri 'self'",
  "form-action 'self'",
].join("; ");

const securityHeaders = [
  { key: "Content-Security-Policy", value: csp },
  { key: "Strict-Transport-Security", value: "max-age=31536000; includeSubDomains; preload" },
  { key: "X-Content-Type-Options", value: "nosniff" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  { key: "X-Frame-Options", value: "DENY" },
  { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=()" },
];

const nextConfig: NextConfig = {
  reactStrictMode: true,
  poweredByHeader: false,
  typedRoutes: false,
  devIndicators: false,
  images: {
    formats: ["image/avif", "image/webp"],
  },
  async headers() {
    return [
      {
        source: "/(.*)",
        headers: securityHeaders,
      },
    ];
  },
};

export default nextConfig;
