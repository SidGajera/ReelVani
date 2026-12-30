import type { Metadata } from "next";
import { GalleryView } from "@/components/studio/gallery-view";

export const metadata: Metadata = {
  title: "Gallery and folders",
  description: "Browse uploaded clips, images, logos, and exports in Your Studio.",
};

export default function GalleryPage() {
  return <GalleryView />;
}
