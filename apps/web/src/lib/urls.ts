// The ONLY file allowed to build URLs on the web side (PROMPT rule 1.4).
import { env } from "./env";

const join = (base: string, path: string) => `${base.replace(/\/+$/, "")}/${path.replace(/^\/+/, "")}`;

export const siteUrl = (path = "/") => join(env.NEXT_PUBLIC_SITE_URL, path);
export const apiUrl = (path = "/") => join(env.NEXT_PUBLIC_API_URL, path);
export const mediaUrl = (storageKey: string) => {
  if (!/^[a-z0-9_./-]{1,255}$/.test(storageKey) || storageKey.includes("..") || storageKey.startsWith("/")) {
    throw new Error("invalid storage key");
  }
  return join(env.NEXT_PUBLIC_MEDIA_BASE_URL, storageKey);
};
