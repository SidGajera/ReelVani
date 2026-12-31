import http from "k6/http";
import { check } from "k6";

const BASE = __ENV.LOAD_BASE_URL || "http://127.0.0.1:8000";
const TOKEN = __ENV.LOAD_AUTH_TOKEN || "";
const BIZ = __ENV.LOAD_BUSINESS_ID || "";
const PROJ = __ENV.LOAD_PROJECT_ID || "";

export const options = {
  vus: 50,
  iterations: 200,
  thresholds: {
    http_req_duration: ["p(95)<1000"],
    http_req_failed: ["rate<0.01"],
  },
};

export default function () {
  const res = http.post(
    `${BASE}/v1/projects/${PROJ}/generate`,
    JSON.stringify({
      idempotency_key: `k6-gen-${__VU}-${__ITER}`,
      options: { reel_9_16: true },
    }),
    {
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${TOKEN}`,
        "X-Business-Id": BIZ,
        "Idempotency-Key": `k6-gen-${__VU}-${__ITER}`,
      },
    }
  );
  check(res, { "generate queued 202 or 402": (r) => r.status === 202 || r.status === 402 });
}
