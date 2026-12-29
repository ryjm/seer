import assert from "node:assert/strict";
import { execFile, spawn } from "node:child_process";
import { createHash } from "node:crypto";
import { once } from "node:events";
import { mkdtemp, open, readFile, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test, { describe } from "node:test";
import { fileURLToPath, pathToFileURL } from "node:url";
import { promisify } from "node:util";

const run = promisify(execFile);
const cookie = "urbauth-~zod=test-cookie";
const sha = data => createHash("sha256").update(data).digest("hex");
const companions = ["LICENSE", "NOTICE", "THIRD-PARTY-LICENSES", "rwkv-engine-source.tar", "WEIGHTS-NOTICE.md"];
const manifest = JSON.stringify({
  engine: { url: "engine.wasm", sha256: sha("engine.wasm").toUpperCase() },
  weights: { url: "weights.bin", sha256: sha("weights.bin") },
  files: Object.fromEntries(companions.map(name => [name, sha(name)])),
}) + "\n";
const pin = {
  artifact_url: `/apps/seer/rwkv/${sha(manifest)}`,
  artifact_hash: sha(manifest),
  engine_sha256: sha("engine.wasm"),
  weights_sha256: sha("weights.bin"),
};
const hex = BigInt("0x" + pin.artifact_hash).toString(16).replace(/.(?=(....)+$)/g, "$&.");
const payload = `[%set-rwkv-config [%.y .~0.875000 1.234 10 \`'${pin.artifact_url}' \`0x${hex}]]\n`;

async function fixture(t, ship = "http://[::1]") {
  const dir = await mkdtemp(join(tmpdir(), "release pin "));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const file = join(dir, "release.json");
  const state = {
    config: { enabled: true, target_ppm: 875000, max_daily: 1234, min_daily: 10,
      artifact_hash: pin.artifact_hash, artifact_url: pin.artifact_url },
    manifest, status: 200,
  };
  await writeFile(join(dir, "curl"), `#!/usr/bin/env bash
    read -r header
    [[ $header = "Cookie: $SEER_COOKIE" ]] || exit 1
    if [[ \${!#} = "$SHIP/apps/seer/rwkv" ]]; then echo 405; exit; fi
    if [[ $REFUSE && \${!#} = "$SHIP$MANIFEST" ]]; then echo 409; else echo 201; fi
  `, { mode: 0o755 });
  const mock = join(dir, "fetch.mjs");
  await writeFile(mock, `
    import { appendFileSync } from "node:fs";
    const { config, status, manifest } = JSON.parse(process.env.RELEASE);
    globalThis.fetch = async (url, options) => {
      new Headers(options.headers);
      if (options.headers.Cookie !== process.env.SEER_COOKIE || options.redirect !== "manual"
          || url.origin !== process.env.SHIP || options.method) throw new Error("Unexpected request");
      appendFileSync(process.env.LOG, url.pathname + "\\n");
      if (url.pathname === process.env.MANIFEST) return new Response(manifest, { status });
      if (url.pathname === "/~/scry/seer/rwkv.json") return Response.json(config);
      throw new Error("Unexpected path");
    };
  `);
  const log = join(dir, "requests");
  await writeFile(log, "");
  const env = { PATH: dir + ":" + process.env.PATH, SEER_COOKIE: cookie,
    SHIP: ship, MANIFEST: pin.artifact_url, LOG: log };
  state.upload = (...flags) => run(fileURLToPath(new URL("upload-rwkv-artifact", import.meta.url)),
    [...flags, ship, dir], { env: { ...env, REFUSE: state.refuse ? "1" : "" } });
  state.verify = async (sessionCookie = cookie) => {
    const stdout = await open(join(dir, "stdout"), "w+");
    const stderr = await open(join(dir, "stderr"), "w+");
    try {
      const args = ["--import", pathToFileURL(mock).href,
        fileURLToPath(new URL("rollback-rwkv-artifact.mjs", import.meta.url)), ship, file];
      const child = spawn(process.execPath, args, {
        env: { ...env, SEER_COOKIE: sessionCookie, RELEASE: JSON.stringify(state) },
        stdio: ["ignore", stdout.fd, stderr.fd],
      });
      const [code] = await once(child, "close");
      const output = { stdout: await readFile(join(dir, "stdout"), "utf8"),
        stderr: await readFile(join(dir, "stderr"), "utf8") };
      if (code !== 0) throw Object.assign(new Error(output.stderr), output, { code });
      return output;
    } finally {
      await stdout.close();
      await stderr.close();
    }
  };
  state.requests = async () => (await readFile(log, "utf8")).split("\n").filter(Boolean);
  state.save = value => writeFile(file, JSON.stringify(value));
  return { dir, file, state };
}

describe("RWKV artifact rollback", { concurrency: true }, () => {
  test("recorded pin describes the accepted snapshot and leaves upload output unchanged", async t => {
    const { dir, file, state } = await fixture(t);
    for (const name of [...companions, "engine.wasm", "weights.bin"]) await writeFile(join(dir, name), name);
    await writeFile(join(dir, "manifest.json"), manifest);
    const original = await state.upload();
    const recorded = await state.upload("--record-pin", file);
    assert.deepEqual(recorded, original);
    const text = await readFile(file, "utf8");
    const { uploader_commit, committed_at, ...release } = JSON.parse(text);
    assert.deepEqual(release, pin);
    if (uploader_commit !== null) {
      assert.match(uploader_commit, /^[a-f0-9]{40,64}$/);
      assert.ok(Number.isFinite(Date.parse(committed_at)));
    }
    assert.ok(!text.includes(cookie));
    await state.upload("--record-pin", file);
    assert.equal(await readFile(file, "utf8"), text);
    assert.equal((await state.verify()).stdout, payload);
    state.refuse = true;
    await state.save({ previous: true });
    await assert.rejects(state.upload("--record-pin", file), /HTTP 409/);
    assert.deepEqual(JSON.parse(await readFile(file)), { previous: true });
  });

  test("rollback prints the payload on drift and verifies activation without writing to the ship", async t => {
    const { state } = await fixture(t);
    await state.save(pin);
    const active = state.config;
    for (const drift of [{ artifact_url: null }, { artifact_hash: sha("other") }, { enabled: false }]) {
      state.config = { ...active, ...drift };
      await assert.rejects(state.verify(), { code: 1, stdout: payload, stderr: /Active RWKV config differs/ });
    }
    state.config = active;
    assert.deepEqual(await state.verify(), { stdout: payload, stderr: "" });
    assert.deepEqual(await state.requests(), Array(4).fill([pin.artifact_url, "/~/scry/seer/rwkv.json"]).flat());
  });

  test("rollback accepts local HTTP and keeps invalid cookies out of diagnostics", async t => {
    const { state } = await fixture(t, "http://localhost");
    await state.save(pin);
    assert.deepEqual(await state.verify(), { stdout: payload, stderr: "" });
    await assert.rejects(state.verify(cookie + "\ninvalid"), {
      code: 1, stdout: "", stderr: "Request failed\n",
    });
    assert.deepEqual(await state.requests(), [pin.artifact_url, "/~/scry/seer/rwkv.json"]);
  });

  test("rollback refuses missing, redirected or changed manifests and wrong component hashes", async t => {
    const { state } = await fixture(t);
    await state.save(pin);
    for (const status of [404, 302, 403]) {
      state.status = status;
      state.manifest = cookie;
      await assert.rejects(state.verify(), { code: 1, stdout: "", stderr: /^Manifest unavailable \(HTTP \d+\)\n$/ });
    }
    state.status = 200;
    state.manifest = manifest.trim();
    await assert.rejects(state.verify(), { code: 1, stdout: "", stderr: /Manifest hash mismatch/ });
    state.manifest = manifest;
    for (const key of ["engine", "weights"]) {
      await state.save({ ...pin, [`${key}_sha256`]: sha("wrong") });
      await assert.rejects(state.verify(), { code: 1, stdout: "", stderr: new RegExp(key + " digest mismatch") });
    }
    assert.deepEqual(await state.requests(), Array(6).fill(pin.artifact_url));
  });

  test("invalid pin cannot redirect verification or supply a partial digest", async t => {
    const { state } = await fixture(t);
    for (const bad of [{ artifact_url: "/other" }, { artifact_hash: sha("wrong") }, { weights_sha256: "abc" }]) {
      await state.save({ ...pin, ...bad });
      await assert.rejects(state.verify(), { code: 1, stdout: "", stderr: /Invalid release pin/ });
    }
    assert.deepEqual(await state.requests(), []);
  });
});
