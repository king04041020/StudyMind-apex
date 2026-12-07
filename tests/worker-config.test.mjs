import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

test("Worker rate limit permits one complete 12-page course import", async () => {
  const configText = await readFile(new URL("../wrangler.jsonc", import.meta.url), "utf8");
  const config = JSON.parse(configText);
  const limiter = config.ratelimits?.find((item) => item.name === "CHAT_USER_LIMITER");
  assert.ok(limiter, "CHAT_USER_LIMITER must be configured");
  assert.equal(limiter.simple.period, 60, "rate-limit window must remain 60 seconds");
  assert.ok(limiter.simple.limit >= 12, "rate limit must allow all 12 pages in one course import");
  assert.ok(limiter.simple.limit <= 20, "rate limit must remain bounded to protect the AI service");
});

test("course import supports gallery multi-selection and camera batches capped at 12", async () => {
  const source = await readFile(new URL("../lib/main.dart", import.meta.url), "utf8");
  assert.match(source, /pickMultiImage\(/, "gallery must allow selecting multiple pages");
  assert.match(source, /while\s*\(photos\.length\s*<\s*12\)/, "camera capture must be capped at 12 pages");
  assert.match(source, /photos\.length\s*>\s*12/, "the import must reject batches above 12 pages");
});
