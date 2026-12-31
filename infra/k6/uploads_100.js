import http from "k6/http";
import { check } from "k6";

const BASE = __ENV.LOAD_BASE_URL || "http://127.0.0.1:8000";
const TOKEN = __ENV.LOAD_AUTH_TOKEN || "";
const BIZ = __ENV.LOAD_BUSINESS_ID || "";

export const options = {
  vus: 100,
  iterations: 100,
  thresholds: {
    http_req_duration: ["p(95)<1000"],
    http_req_failed: ["rate<0.01"],
  },
};

export default function () {
  const res = http.post(
    `${BASE}/v1/assets/uploads`,
    JSON.stringify({ kind: "source_video", mime: "video/mp4", bytes: 524288 }),
    {
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${TOKEN}`,
        "X-Business-Id": BIZ,
        "Idempotency-Key": `k6-up-${__VU}-${__ITER}`,
      },
    }
  );
  check(res, { "upload init 201": (r) => r.status === 201 });
}
