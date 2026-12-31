// The ONLY place that calls fetch() on the API (PROMPT rule 1.10). A CI check fails on fetch( elsewhere.
// All API request/response types come strictly from generated ./api-types.ts (packages/shared-contracts).
import type { components } from "./api-types";
import { apiUrl } from "./urls";
import { mapError, type Problem, type UserError } from "./error-map";
import type { BusinessDetailsInput } from "./validation/business";

export type OtpRequestBody = components["schemas"]["OtpRequestBody"];
export type OtpRequestResponse = components["schemas"]["OtpRequestResponse"];
export type OtpVerifyBody = components["schemas"]["OtpVerifyBody"];
export type TokenPairResponse = components["schemas"]["TokenPairResponse"];
export type MeResponse = components["schemas"]["MeResponse"];
export type ProfileResponse = components["schemas"]["ProfileResponse"];
export type ProfileUpdateBody = components["schemas"]["ProfileUpdateBody"];
export type BusinessCreateBody = components["schemas"]["BusinessCreateBody"];
export type BusinessUpdateBody = components["schemas"]["BusinessUpdateBody"];
export type BusinessResponse = components["schemas"]["BusinessResponse"];
export type BusinessListResponse = components["schemas"]["BusinessListResponse"];
export type BrandMemoryItem = components["schemas"]["BrandMemoryItem"];
export type BrandMemoryListResponse = components["schemas"]["BrandMemoryListResponse"];
export type BrandMemoryPutBody = components["schemas"]["BrandMemoryPutBody"];
export type LogoUploadContractBody = components["schemas"]["LogoUploadContractBody"];
export type LogoUploadContractResponse = components["schemas"]["LogoUploadContractResponse"];
export type UploadCreateBody = components["schemas"]["UploadCreateBody"];
export type UploadCreateResponse = components["schemas"]["UploadCreateResponse"];
export type UploadCompleteBody = components["schemas"]["UploadCompleteBody"];
export type UploadCompleteResponse = components["schemas"]["UploadCompleteResponse"];
export type AssetListItem = components["schemas"]["AssetListItem"];
export type AssetListResponse = components["schemas"]["AssetListResponse"];
export type SignedAssetUrlResponse = components["schemas"]["SignedAssetUrlResponse"];
export type AdminDashboardResponse = components["schemas"]["AdminDashboardResponse"];
export type ProviderStatusItem = components["schemas"]["ProviderStatusItem"];
export type ProviderTestResponse = components["schemas"]["ProviderTestResponse"];
export type RouteItem = components["schemas"]["RouteItem"];
export type KillSwitchResponse = components["schemas"]["KillSwitchResponse"];
export type EdlDocument = components["schemas"]["EdlDocument"];
export type EdlStateResponse = components["schemas"]["EdlStateResponse"];
export type SuggestionsResponse = components["schemas"]["SuggestionsResponse"];
export type SuggestionItem = components["schemas"]["SuggestionItem"];
export type InstructionPreviewResponse = components["schemas"]["InstructionPreviewResponse"];
export type AnalyzeResponse = components["schemas"]["AnalyzeResponse"];
export type ProjectListResponse = components["schemas"]["ProjectListResponse"];
export type ProjectResponse = components["schemas"]["ProjectResponse"];
export type PolicyCheckResponse = components["schemas"]["PolicyCheckResponse"];
export type GenerateOptions = components["schemas"]["GenerateOptions"];
export type GenerateResponse = components["schemas"]["GenerateResponse"];
export type JobResponse = components["schemas"]["JobResponse"];
export type JobOutputItem = components["schemas"]["JobOutputItem"];
export type JobCancelResponse = components["schemas"]["JobCancelResponse"];
export type RetryFailedResponse = components["schemas"]["RetryFailedResponse"];
export type DownloadAllResponse = components["schemas"]["DownloadAllResponse"];
export type ShareLinkResponse = components["schemas"]["ShareLinkResponse"];
export type UsageResponse = components["schemas"]["UsageResponse"];
export type PlansListResponse = components["schemas"]["PlansListResponse"];
export type PlanItemResponse = components["schemas"]["PlanItemResponse"];
export type WaitlistJoinBody = components["schemas"]["WaitlistJoinBody"];
export type WaitlistJoinResponse = components["schemas"]["WaitlistJoinResponse"];
export type MarketingEventBody = components["schemas"]["MarketingEventBody"];

export class ApiError extends Error {
  constructor(public user: UserError, public status?: number) {
    super(user.message);
  }
}

const ACCESS_TOKEN_KEY = "rv_access_token";
const REFRESH_TOKEN_KEY = "rv_refresh_token";
const ACTIVE_BUSINESS_KEY = "rv_active_business_id";

function readStorage(key: string): string {
  if (typeof window === "undefined") return "";
  try {
    return window.sessionStorage.getItem(key) ?? "";
  } catch {
    return "";
  }
}

function writeStorage(key: string, value: string): void {
  if (typeof window === "undefined") return;
  try {
    if (value) {
      window.sessionStorage.setItem(key, value);
    } else {
      window.sessionStorage.removeItem(key);
    }
  } catch {
    // storage disabled
  }
}

export function saveTokens(tokens: Pick<TokenPairResponse, "access_token" | "refresh_token">): void {
  writeStorage(ACCESS_TOKEN_KEY, tokens.access_token);
  writeStorage(REFRESH_TOKEN_KEY, tokens.refresh_token);
}

export function clearSession(): void {
  writeStorage(ACCESS_TOKEN_KEY, "");
  writeStorage(REFRESH_TOKEN_KEY, "");
  writeStorage(ACTIVE_BUSINESS_KEY, "");
}

export function getAccessToken(): string {
  return readStorage(ACCESS_TOKEN_KEY);
}

export function getRefreshToken(): string {
  return readStorage(REFRESH_TOKEN_KEY);
}

export function getActiveBusinessId(): string {
  return readStorage(ACTIVE_BUSINESS_KEY);
}

export function setActiveBusinessId(businessId: string): void {
  writeStorage(ACTIVE_BUSINESS_KEY, businessId);
}

function csrf(): string {
  if (typeof document === "undefined") return "";
  return document.cookie.split("; ").find((c) => c.startsWith("csrf="))?.split("=")[1] ?? "";
}

export type SaveBusinessDetailsResult =
  | {
      connected: false;
      endpoint: string;
      method: "POST";
      payload: BusinessDetailsInput;
    }
  | {
      connected: true;
      publicId: string;
      payload: BusinessDetailsInput;
    };

/**
 * Legacy typed helper kept for Step 1 business form tests.
 */
export async function saveBusinessDetails(
  input: BusinessDetailsInput,
): Promise<SaveBusinessDetailsResult> {
  await Promise.resolve();
  return {
    connected: false,
    endpoint: "/api/v1/brand",
    method: "POST",
    payload: input,
  };
}

export async function api<T>(
  path: string,
  init: RequestInit & { businessId?: string; skipAuth?: boolean } = {},
): Promise<T> {
  const { businessId, skipAuth, ...rest } = init;
  const method = (rest.method ?? "GET").toUpperCase();
  const headers = new Headers(rest.headers);
  if (rest.body && !headers.has("Content-Type")) headers.set("Content-Type", "application/json");
  if (method !== "GET") headers.set("X-CSRF-Token", csrf());

  if (!skipAuth) {
    const token = getAccessToken();
    if (token && !headers.has("Authorization")) {
      headers.set("Authorization", `Bearer ${token}`);
    }
  }
  const activeBusiness = businessId ?? getActiveBusinessId();
  if (activeBusiness && !headers.has("X-Business-Id")) {
    headers.set("X-Business-Id", activeBusiness);
  }

  let res: Response;
  try {
    res = await fetch(apiUrl(path), { ...rest, headers, credentials: "include" });
  } catch {
    throw new ApiError(mapError(null, true));
  }
  if (res.ok) return (res.status === 204 ? undefined : await res.json()) as T;
  let problem: Problem | null = null;
  try {
    problem = (await res.json()) as Problem;
  } catch {
    /* non JSON error body */
  }
  throw new ApiError(
    mapError(problem ?? { status: res.status, code: "unknown", request_id: "" }),
    res.status,
  );
}

export function requestOtp(body: OtpRequestBody): Promise<OtpRequestResponse> {
  return api<OtpRequestResponse>("/auth/otp/request", {
    method: "POST",
    body: JSON.stringify(body),
    skipAuth: true,
  });
}

export async function verifyOtp(body: OtpVerifyBody): Promise<TokenPairResponse> {
  const tokens = await api<TokenPairResponse>("/auth/otp/verify", {
    method: "POST",
    body: JSON.stringify(body),
    skipAuth: true,
  });
  saveTokens(tokens);
  return tokens;
}

export async function logoutSession(): Promise<void> {
  const refresh = getRefreshToken();
  if (refresh) {
    try {
      await api("/auth/logout", {
        method: "POST",
        body: JSON.stringify({ refresh_token: refresh }),
        skipAuth: true,
      });
    } catch {
      // Clear local session regardless.
    }
  }
  clearSession();
}

export function fetchMe(): Promise<MeResponse> {
  return api<MeResponse>("/me");
}

export function fetchMyProfile(): Promise<ProfileResponse> {
  return api<ProfileResponse>("/me/profile");
}

export function updateMyProfile(body: ProfileUpdateBody): Promise<ProfileResponse> {
  return api<ProfileResponse>("/me/profile", {
    method: "PUT",
    body: JSON.stringify(body),
  });
}

export function listBusinesses(): Promise<BusinessListResponse> {
  return api<BusinessListResponse>("/businesses");
}

export function createBusiness(body: BusinessCreateBody): Promise<BusinessResponse> {
  return api<BusinessResponse>("/businesses", {
    method: "POST",
    body: JSON.stringify(body),
  });
}

export function updateBusiness(businessId: string, body: BusinessUpdateBody): Promise<BusinessResponse> {
  return api<BusinessResponse>(`/businesses/${businessId}`, {
    method: "PUT",
    body: JSON.stringify(body),
  });
}

export function archiveBusiness(businessId: string): Promise<void> {
  return api<void>(`/businesses/${businessId}`, {
    method: "DELETE",
  });
}

export function requestLogoUploadContract(
  businessId: string,
  body: LogoUploadContractBody,
): Promise<LogoUploadContractResponse> {
  return api<LogoUploadContractResponse>(`/businesses/${businessId}/logo`, {
    method: "POST",
    body: JSON.stringify(body),
  });
}

export function fetchBrandMemory(businessId: string): Promise<BrandMemoryListResponse> {
  return api<BrandMemoryListResponse>("/brand-memory", { businessId });
}

export function saveBrandMemory(
  businessId: string,
  body: BrandMemoryPutBody,
): Promise<BrandMemoryListResponse> {
  return api<BrandMemoryListResponse>("/brand-memory", {
    method: "PUT",
    body: JSON.stringify(body),
    businessId,
  });
}

export function createAssetUpload(
  businessId: string,
  body: UploadCreateBody,
): Promise<UploadCreateResponse> {
  return api<UploadCreateResponse>("/assets/uploads", {
    method: "POST",
    body: JSON.stringify(body),
    businessId,
  });
}

export function completeAssetUpload(
  businessId: string,
  assetId: string,
  body: UploadCompleteBody,
): Promise<UploadCompleteResponse> {
  return api<UploadCompleteResponse>(`/assets/uploads/${assetId}/complete`, {
    method: "POST",
    body: JSON.stringify(body),
    businessId,
  });
}

export function listAssets(
  businessId: string,
  kind?: string,
): Promise<AssetListResponse> {
  const qs = kind ? `?kind=${encodeURIComponent(kind)}&limit=50` : "?limit=50";
  return api<AssetListResponse>(`/assets${qs}`, { businessId });
}

export function getAssetSignedUrl(
  businessId: string,
  assetId: string,
): Promise<SignedAssetUrlResponse> {
  return api<SignedAssetUrlResponse>(`/assets/${assetId}/url`, { businessId });
}

export function deleteAsset(businessId: string, assetId: string): Promise<void> {
  return api<void>(`/assets/${assetId}`, {
    method: "DELETE",
    businessId,
  });
}

export function uploadPartWithProgress(
  url: string,
  chunk: Blob,
  onProgress: (loadedBytes: number) => void,
  signal?: AbortSignal,
): Promise<string> {
  return new Promise((resolve, reject) => {
    const xhr = new XMLHttpRequest();
    xhr.open("PUT", url);
    xhr.upload.onprogress = (ev) => {
      if (ev.lengthComputable) onProgress(ev.loaded);
    };
    xhr.onload = () => {
      if (xhr.status >= 200 && xhr.status < 300) {
        const etag = xhr.getResponseHeader("ETag") ?? '"uploaded"';
        resolve(etag);
      } else {
        reject(new Error(`Part upload failed (${xhr.status})`));
      }
    };
    xhr.onerror = () => reject(new Error("Network error while uploading chunk"));
    xhr.onabort = () => reject(new Error("aborted"));
    if (signal) {
      signal.addEventListener("abort", () => xhr.abort(), { once: true });
    }
    xhr.send(chunk);
  });
}

export function fetchAdminAiDashboard(): Promise<AdminDashboardResponse> {
  return api<AdminDashboardResponse>("/admin/ai/dashboard");
}

export function toggleAdminAiProvider(
  provider: "openai" | "gemini" | "claude",
  enabled: boolean,
): Promise<ProviderStatusItem> {
  return api<ProviderStatusItem>(`/admin/ai/providers/${provider}`, {
    method: "PUT",
    body: JSON.stringify({ enabled }),
  });
}

export function testAdminAiProvider(
  provider: "openai" | "gemini" | "claude",
): Promise<ProviderTestResponse> {
  return api<ProviderTestResponse>(`/admin/ai/providers/${provider}/test`, {
    method: "POST",
  });
}

export function setAdminAiKillSwitch(enabled: boolean): Promise<KillSwitchResponse> {
  return api<KillSwitchResponse>("/admin/ai/kill-switch", {
    method: "PUT",
    body: JSON.stringify({ enabled }),
  });
}

export function fetchProjectEdl(businessId: string, projectId: string): Promise<EdlStateResponse> {
  return api<EdlStateResponse>(`/projects/${projectId}/edl`, { businessId });
}

export function saveProjectEdl(
  businessId: string,
  projectId: string,
  expectedEdlVersion: number,
  edl: EdlDocument,
): Promise<EdlStateResponse> {
  return api<EdlStateResponse>(`/projects/${projectId}/edl`, {
    method: "PUT",
    body: JSON.stringify({ expected_edl_version: expectedEdlVersion, edl }),
    businessId,
  });
}

export function analyzeProject(
  businessId: string,
  projectId: string,
  language: "gu" | "hi" | "mr" | "en",
): Promise<AnalyzeResponse> {
  return api<AnalyzeResponse>(`/projects/${projectId}/analyze`, {
    method: "POST",
    body: JSON.stringify({ language, include_hook_check: true }),
    businessId,
  });
}

export function fetchProjectSuggestions(
  businessId: string,
  projectId: string,
): Promise<SuggestionsResponse> {
  return api<SuggestionsResponse>(`/projects/${projectId}/suggestions`, { businessId });
}

export function previewEditInstruction(
  businessId: string,
  projectId: string,
  instruction: string,
): Promise<InstructionPreviewResponse> {
  return api<InstructionPreviewResponse>(`/projects/${projectId}/instructions/preview`, {
    method: "POST",
    body: JSON.stringify({ instruction }),
    businessId,
  });
}

export function applyProjectSuggestion(
  businessId: string,
  projectId: string,
  suggestionId: string,
): Promise<EdlStateResponse> {
  return api<EdlStateResponse>(`/projects/${projectId}/suggestions/${suggestionId}/apply`, {
    method: "POST",
    businessId,
  });
}

export function fetchProjects(businessId: string): Promise<ProjectListResponse> {
  return api<ProjectListResponse>("/projects?limit=20", { businessId });
}

export function createProject(
  businessId: string,
  title: string,
  edl?: EdlDocument,
): Promise<ProjectResponse> {
  return api<ProjectResponse>("/projects", {
    method: "POST",
    body: JSON.stringify(edl ? { title, edl } : { title }),
    businessId,
  });
}

export function runPolicyCheck(
  businessId: string,
  projectId: string,
  opts: { transcript_text?: string; has_organic_proof?: boolean } = {},
): Promise<PolicyCheckResponse> {
  return api<PolicyCheckResponse>(`/projects/${projectId}/policy-check`, {
    method: "POST",
    body: JSON.stringify(opts),
    businessId,
  });
}

export function fetchLatestPolicyCheck(
  businessId: string,
  projectId: string,
): Promise<PolicyCheckResponse> {
  return api<PolicyCheckResponse>(`/projects/${projectId}/policy-check`, { businessId });
}

export function generateProject(
  businessId: string,
  projectId: string,
  idempotencyKey: string,
  options: GenerateOptions,
): Promise<GenerateResponse> {
  return api<GenerateResponse>(`/projects/${projectId}/generate`, {
    method: "POST",
    body: JSON.stringify({ idempotency_key: idempotencyKey, options }),
    businessId,
  });
}

export function fetchJob(businessId: string, jobId: string): Promise<JobResponse> {
  return api<JobResponse>(`/jobs/${jobId}`, { businessId });
}

export function cancelJob(businessId: string, jobId: string): Promise<JobCancelResponse> {
  return api<JobCancelResponse>(`/jobs/${jobId}/cancel`, {
    method: "POST",
    businessId,
  });
}

export function retryFailedOutputs(
  businessId: string,
  jobId: string,
): Promise<RetryFailedResponse> {
  return api<RetryFailedResponse>(`/jobs/${jobId}/retry-failed`, {
    method: "POST",
    businessId,
  });
}

export function requestDownloadAllZip(
  businessId: string,
  jobId: string,
): Promise<DownloadAllResponse> {
  return api<DownloadAllResponse>(`/jobs/${jobId}/download-all`, {
    method: "POST",
    businessId,
  });
}

export function getAssetDownloadUrl(
  businessId: string,
  assetId: string,
): Promise<SignedAssetUrlResponse> {
  return api<SignedAssetUrlResponse>(`/assets/${assetId}/url?download=1`, { businessId });
}

export function createAssetShareLink(
  businessId: string,
  assetId: string,
): Promise<ShareLinkResponse> {
  return api<ShareLinkResponse>(`/assets/${assetId}/share-link`, {
    method: "POST",
    businessId,
  });
}

export function fetchUsage(businessId: string): Promise<UsageResponse> {
  return api<UsageResponse>("/usage", { businessId });
}

export interface JobProgressEvent {
  job_id?: string;
  state?: string;
  progress_pct?: number;
  stage?: string | null;
  error_code?: string | null;
}

/**
 * Subscribe to authenticated SSE progress events (falls back to polling on error).
 */
export async function streamJobEvents(
  businessId: string,
  jobId: string,
  signal: AbortSignal,
  onEvent: (event: JobProgressEvent) => void,
): Promise<void> {
  const headers = new Headers({ Accept: "text/event-stream" });
  const token = getAccessToken();
  if (token) headers.set("Authorization", `Bearer ${token}`);
  if (businessId) headers.set("X-Business-Id", businessId);

  const res = await fetch(apiUrl(`/jobs/${jobId}/events`), {
    headers,
    signal,
    credentials: "include",
  });
  if (!res.ok || !res.body) {
    throw new Error(`SSE unavailable (${res.status})`);
  }

  const reader = res.body.getReader();
  const decoder = new TextDecoder();
  let buffer = "";
  while (!signal.aborted) {
    const { done, value } = await reader.read();
    if (done) break;
    buffer += decoder.decode(value, { stream: true });
    const frames = buffer.split("\n\n");
    buffer = frames.pop() ?? "";
    for (const frame of frames) {
      const dataLine = frame.split("\n").find((l) => l.startsWith("data:"));
      if (!dataLine) continue;
      const raw = dataLine.slice(5).trim();
      if (!raw) continue;
      try {
        onEvent(JSON.parse(raw) as JobProgressEvent);
      } catch {
        // Ignore keepalive or malformed frame.
      }
    }
  }
}

export async function fetchPublicPlansServer(): Promise<PlansListResponse | null> {
  const { env } = await import("./env");
  const base = (env.API_INTERNAL_URL || env.NEXT_PUBLIC_API_URL).replace(/\/$/, "");
  try {
    const res = await fetch(`${base}/v1/plans`, {
      next: { revalidate: 300 },
      signal: AbortSignal.timeout(4000),
    });
    if (!res.ok) return null;
    return (await res.json()) as PlansListResponse;
  } catch {
    return null;
  }
}

export async function submitWaitlist(body: WaitlistJoinBody): Promise<WaitlistJoinResponse> {
  const res = await fetch(apiUrl("/v1/waitlist"), {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  if (!res.ok) {
    let payload: Problem | null = null;
    try {
      payload = (await res.json()) as Problem;
    } catch {
      payload = null;
    }
    throw new ApiError(mapError(payload), res.status);
  }
  return (await res.json()) as WaitlistJoinResponse;
}

export async function sendMarketingEvent(body: MarketingEventBody): Promise<void> {
  try {
    await fetch(apiUrl("/v1/analytics/event"), {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body),
      keepalive: true,
    });
  } catch {
    // Non-blocking cookie-free telemetry.
  }
}
