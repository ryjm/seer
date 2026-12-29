#!/usr/bin/env node
// Read-only. Use stdout as the payload of a %seer-action command, then
// run again to verify the active pin. Preserve the ship's scheduling limits.
import { createHash } from "node:crypto";
import { readFile } from "node:fs/promises";

const digest = value => typeof value === "string" && /^[a-f0-9]{64}$/.test(value);

function restorePayload(pin, config) {
  const { target_ppm, max_daily, min_daily } = config;
  if (![target_ppm, max_daily, min_daily].every(n => Number.isSafeInteger(n) && n >= 0)
      || target_ppm > 1_000_000 || min_daily > max_daily) {
    throw new Error("Invalid scheduling limits in RWKV config");
  }
  const decimal = n => String(n).replace(/\B(?=(\d{3})+$)/g, ".");
  const hash = pin.artifact_hash.replace(/^0+(?=.)/, "").replace(/\B(?=(\w{4})+$)/g, ".");
  const target = (target_ppm / 1_000_000).toFixed(6);
  return `[%set-rwkv-config [%.y .~${target} ${decimal(max_daily)} ${decimal(min_daily)} \`'${pin.artifact_url}' \`0x${hash}]]`;
}

async function verify(ship, file) {
  const cookie = process.env.SEER_COOKIE;
  if (!cookie) throw new Error("SEER_COOKIE is required");
  const url = new URL(ship);
  const loopback = /^127\./.test(url.hostname) && /^\d+(\.\d+){3}$/.test(url.hostname)
    || url.hostname === "[::1]" || url.hostname === "localhost";
  if (ship.replace(/\/$/, "") !== url.origin ||
      !(url.protocol === "https:" || (url.protocol === "http:" && loopback))) {
    throw new Error("Expected an HTTPS origin or HTTP loopback address");
  }
  const pin = JSON.parse(await readFile(file, "utf8"));
  if (![pin?.artifact_hash, pin?.engine_sha256, pin?.weights_sha256].every(digest)
      || pin.artifact_url !== `/apps/seer/rwkv/${pin.artifact_hash}`) {
    throw new Error("Invalid release pin");
  }
  async function get(path, name) {
    let response;
    try {
      response = await fetch(new URL(path, url), {
        headers: { Cookie: cookie }, redirect: "manual", signal: AbortSignal.timeout(30_000),
      });
      if (response.status === 200) return Buffer.from(await response.arrayBuffer());
    } catch {
      // Header validation errors can include the entire cookie.
      throw new Error("Request failed");
    }
    throw new Error(`${name} unavailable (HTTP ${response.status})`);
  }
  const bytes = await get(pin.artifact_url, "Manifest");
  if (createHash("sha256").update(bytes).digest("hex") !== pin.artifact_hash) {
    throw new Error("Manifest hash mismatch");
  }
  const manifest = JSON.parse(bytes);
  for (const key of ["engine", "weights"]) {
    const hash = manifest?.[key]?.sha256;
    if (typeof hash !== "string" || hash.toLowerCase() !== pin[`${key}_sha256`]) {
      throw new Error(`Manifest ${key} digest mismatch`);
    }
  }
  const config = JSON.parse(await get("/~/scry/seer/rwkv.json", "RWKV config"));
  console.log(restorePayload(pin, config));
  if (config.enabled !== true || config.artifact_url !== pin.artifact_url
      || config.artifact_hash !== pin.artifact_hash) {
    throw new Error("Active RWKV config differs from the release pin");
  }
}

if (process.argv.length !== 4) {
  console.error("usage: SEER_COOKIE=<cookie> tools/rollback-rwkv-artifact.mjs SHIP-URL PIN");
  process.exitCode = 2;
} else {
  try {
    await verify(...process.argv.slice(2));
  } catch (error) {
    console.error(error instanceof SyntaxError ? "Invalid JSON" : error.message);
    process.exitCode = 1;
  }
}
