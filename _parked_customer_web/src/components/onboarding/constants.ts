// Shared Step 4 onboarding constants and WCAG AA client-side swatch preview helper.
// Zero em dashes in any user-facing copy.

export const BUSINESS_CATEGORIES = [
  "Farm fresh",
  "Home kitchen",
  "Flour mill",
  "Cold-pressed oil",
  "Wholesale grain",
] as const;

export const INTRO_SLIDES = [
  {
    eyebrow: "Your Studio",
    title: "Turn quick shop clips into clean reels",
    body: "Record on your phone. Reelvani prepares tight edits, balanced sound, and readable captions.",
    badge: "No editing skills needed",
  },
  {
    eyebrow: "Your real voice",
    title: "Zero-AI Face Lock keeps it truly you",
    body: "We never generate fake faces or voices. Every reel uses only what you recorded.",
    badge: "Face Lock on",
  },
  {
    eyebrow: "Regional captions",
    title: "Gujarati, Hindi, Marathi, or English",
    body: "Captions stay crisp and readable in the script your customers actually use.",
    badge: "4 languages",
  },
  {
    eyebrow: "Brand memory",
    title: "Set your rules once and relax",
    body: "Your tone, category style, and locked rule Never blame customers stay remembered per business.",
    badge: "Multi-business ready",
  },
  {
    eyebrow: "You stay in control",
    title: "Approve every reel before sharing",
    body: "Nothing posts without your approval. Easy undo anytime.",
    badge: "Ready to start",
  },
] as const;

function channelToLinear(c: number): number {
  const s = c / 255;
  return s <= 0.03928 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
}

function relativeLuminance(hex: string): number {
  const r = Number.parseInt(hex.slice(1, 3), 16);
  const g = Number.parseInt(hex.slice(3, 5), 16);
  const b = Number.parseInt(hex.slice(5, 7), 16);
  return 0.2126 * channelToLinear(r) + 0.7152 * channelToLinear(g) + 0.0722 * channelToLinear(b);
}

export function contrastRatio(hexA: string, hexB = "#FFFFFF"): number {
  const la = relativeLuminance(hexA);
  const lb = relativeLuminance(hexB);
  return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05);
}

export function ensureWcagAaHex(dominantHex: string, backgroundHex = "#FFFFFF"): string {
  const clean = dominantHex.trim().toUpperCase();
  if (!/^#[0-9A-F]{6}$/.test(clean)) return "#059669";
  if (contrastRatio(clean, backgroundHex) >= 4.5) return clean;
  const r = Number.parseInt(clean.slice(1, 3), 16);
  const g = Number.parseInt(clean.slice(3, 5), 16);
  const b = Number.parseInt(clean.slice(5, 7), 16);
  for (let step = 1; step < 20; step += 1) {
    const factor = 1 - step * 0.05;
    const adj =
      "#" +
      Math.max(0, Math.floor(r * factor)).toString(16).padStart(2, "0") +
      Math.max(0, Math.floor(g * factor)).toString(16).padStart(2, "0") +
      Math.max(0, Math.floor(b * factor)).toString(16).padStart(2, "0");
    if (contrastRatio(adj.toUpperCase(), backgroundHex) >= 4.5) {
      return adj.toUpperCase();
    }
  }
  return "#059669";
}
