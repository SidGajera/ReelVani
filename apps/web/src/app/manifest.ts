import type { MetadataRoute } from "next";
import { getMessages } from "@/i18n";

export default function manifest(): MetadataRoute.Manifest {
  const t = getMessages("en");
  return {
    name: t.meta.appName,
    short_name: t.meta.shortName,
    description: t.meta.description,
    start_url: "/",
    display: "standalone",
    background_color: "#F6F6F4",
    theme_color: "#F97316",
    icons: [
      {
        src: "/brand/icon.svg",
        sizes: "any",
        type: "image/svg+xml",
        purpose: "any",
      },
      {
        src: "/brand/icon-maskable.svg",
        sizes: "any",
        type: "image/svg+xml",
        purpose: "maskable",
      },
    ],
  };
}
