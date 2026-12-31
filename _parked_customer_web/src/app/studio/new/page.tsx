import type { Metadata } from "next";
import { ChunkedUploader } from "@/components/studio/chunked-uploader";

export const metadata: Metadata = {
  title: "Upload or record clip",
  description: "Chunked presigned upload and 9:16 safe-zone recorder for Your Studio.",
};

export default function UploadPage() {
  return <ChunkedUploader />;
}
