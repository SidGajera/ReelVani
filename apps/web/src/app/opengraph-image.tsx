import { ImageResponse } from "next/og";

export const runtime = "nodejs";
export const alt = "ReelVani: Simple Video Editing for Local Businesses";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default function OpenGraphImage() {
  return new ImageResponse(
    (
      <div
        style={{
          width: "100%",
          height: "100%",
          display: "flex",
          flexDirection: "column",
          justifyContent: "space-between",
          padding: "72px",
          backgroundColor: "#F6F6F4",
          color: "#111827",
          fontFamily: "sans-serif",
        }}
      >
        <div style={{ display: "flex", alignItems: "center", gap: "18px" }}>
          <div
            style={{
              width: "56px",
              height: "56px",
              borderRadius: "14px",
              backgroundColor: "#F97316",
              color: "#FFFFFF",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              fontSize: "30px",
              fontWeight: 800,
            }}
          >
            R
          </div>
          <div style={{ fontSize: "32px", fontWeight: 800 }}>ReelVani</div>
        </div>
        <div style={{ display: "flex", flexDirection: "column", gap: "16px", maxWidth: "900px" }}>
          <div style={{ fontSize: "58px", fontWeight: 800, lineHeight: 1.1 }}>
            Record on your phone. Export a clean business reel.
          </div>
          <div style={{ fontSize: "26px", color: "#374151" }}>
            Regional captions, Policy Shield, and Zero-AI Face Lock for local shops.
          </div>
        </div>
        <div style={{ fontSize: "22px", color: "#6D28D9", fontWeight: 700 }}>
          Nothing posts without your approval. Easy undo anytime.
        </div>
      </div>
    ),
    { ...size },
  );
}
