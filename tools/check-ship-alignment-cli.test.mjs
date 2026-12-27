import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { copyFileSync, mkdtempSync, realpathSync, rmSync, symlinkSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";

test("the canary reports missing configuration from a path with URL special characters", (t) => {
  const dir = mkdtempSync(join(realpathSync(tmpdir()), "seer #100% "));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const script = "check-ship-alignment.mjs";
  for (const file of [script, "seer-tool-contract.json"]) {
    copyFileSync(new URL(file, import.meta.url), join(dir, file));
  }
  const link = join(dir, "canary.mjs");
  symlinkSync(script, link);
  for (const entry of [join(dir, script), link]) {
    const result = spawnSync(process.execPath, [entry], {
      env: { HOME: dir, USERPROFILE: dir }, encoding: "utf8",
    });
    assert.equal(result.status, 2, result.stderr);
    assert.match(result.stderr, /SEER_MCP_URL/);
  }
});

test("importing the canary needs no entry script or configuration", (t) => {
  const dir = mkdtempSync(join(tmpdir(), "seer import "));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const url = new URL("check-ship-alignment.mjs", import.meta.url);
  for (const args of [[], [join(dir, "missing")]]) {
    const result = spawnSync(process.execPath, ["--input-type=module", "-e", `import ${JSON.stringify(url)}`, ...args], {
      env: { HOME: dir, USERPROFILE: dir }, encoding: "utf8",
    });
    assert.equal(result.status, 0, result.stderr);
    assert.equal(result.stderr, "");
  }
});
