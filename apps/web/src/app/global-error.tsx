"use client";

import { getMessages } from "@/i18n";

export default function GlobalError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  const t = getMessages("en");

  return (
    <html lang="en">
      <body
        style={{
          margin: 0,
          minHeight: "100dvh",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          backgroundColor: "#F6F6F4",
          color: "#111827",
          fontFamily: "system-ui, sans-serif",
          padding: "24px",
        }}
      >
        <main
          style={{
            width: "100%",
            maxWidth: "460px",
            backgroundColor: "#FFFFFF",
            borderRadius: "20px",
            border: "1px solid #E5E7EB",
            padding: "28px",
            textAlign: "center",
            boxShadow: "0 8px 30px rgba(17,24,39,0.05)",
          }}
        >
          <h1 style={{ margin: 0, fontSize: "24px", fontWeight: 700 }}>
            {t.states.globalErrorTitle}
          </h1>
          <p style={{ marginTop: "10px", fontSize: "16px", color: "#4B5563" }}>
            {t.states.globalErrorBody}
          </p>
          {error.digest ? (
            <p style={{ marginTop: "12px", fontSize: "12px", color: "#6B7280" }}>
              {t.states.requestIdLabel}: {error.digest}
            </p>
          ) : null}
          <button
            type="button"
            onClick={reset}
            style={{
              marginTop: "22px",
              minHeight: "48px",
              padding: "12px 24px",
              borderRadius: "16px",
              border: "none",
              backgroundColor: "#F97316",
              color: "#111827",
              fontSize: "16px",
              fontWeight: 700,
              cursor: "pointer",
            }}
          >
            {t.common.retry}
          </button>
        </main>
      </body>
    </html>
  );
}
