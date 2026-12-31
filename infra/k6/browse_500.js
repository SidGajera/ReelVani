import http from "k6/http";
import { check, sleep } from "k6";

const BASE = __ENV.LOAD_BASE_URL || "http://127.0.0.1:8000";

export const options = {
  vus: 500,
  duration: "2m",
  thresholds: {
    http_req_duration: ["p(95)<300"],
    http_req_failed: ["rate<0.001"],
  },
};

export default function () {
  const r1 = http.get(`${BASE}/health`);
  check(r1, { "health 200": (r) => r.status === 200 });

  const r2 = http.get(`${BASE}/v1/app/config`);
  check(r2, { "config 200": (r) => r.status === 200 });

  const r3 = http.get(`${BASE}/v1/plans`);
  check(r3, { "plans 200": (r) => r.status === 200 });

  sleep(0.5);
}
