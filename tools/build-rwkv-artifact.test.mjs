// Use a local curl on PATH for both the wrong download and a rebuild
// from the pinned weights supplied by tools/verify-rwkv.
import assert from "node:assert/strict";
import { execFile, spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import {
  cpSync, existsSync, lstatSync, mkdirSync, mkdtempSync, readdirSync, readFileSync,
  realpathSync, rmdirSync, rmSync, symlinkSync, writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";

const root = new URL("../", import.meta.url);
const read = (path) => readFileSync(new URL(path, root));
const text = (path) => read(path).toString("utf8");
const script = fileURLToPath(new URL("tools/build-rwkv-artifact", root));
const sha256 = (bytes) => createHash("sha256").update(bytes).digest("hex");
// the value of NAME=value in the build script
function pinned(name) {
  const value = text("tools/build-rwkv-artifact").match(new RegExp(`^${name}=(\\S+)`, "m"))?.[1];
  assert.ok(value, `tools/build-rwkv-artifact sets ${name}`);
  return value;
}

test("the weights pin names one file wherever the repository names it", () => {
  const weights = pinned("WEIGHTS_SHA256");
  const commit = pinned("UPSTREAM_COMMIT");
  assert.match(weights, /^[0-9a-f]{64}$/);
  assert.match(commit, /^[0-9a-f]{40}$/);
  for (const doc of ["RWKV.md", "rwkv-engine/NOTICE"]) {
    assert.ok(text(doc).includes(weights), `${doc} names the pinned weights`);
    assert.ok(text(doc).includes(commit), `${doc} names the pinned commit`);
  }
  // the notice shipped beside engine.wasm names no other file
  assert.deepEqual(text("rwkv-engine/NOTICE").match(/\b[0-9a-f]{64}\b/g), [weights]);
  // the parity run builds the fork where the weights come from, and reads
  // the weights pin from the build script rather than keeping a copy
  const parity = text("rwkv-engine/parity/run.sh");
  assert.match(parity, new RegExp(`^UPSTREAM_COMMIT=${commit}\\b`, "m"));
  assert.equal(parity.match(/\b[0-9a-f]{64}\b/), null);
  assert.equal(sha256(read("rwkv-engine/WEIGHTS-NOTICE.md")), pinned("WEIGHTS_NOTICE_SHA256"),
    "rwkv-engine/WEIGHTS-NOTICE.md is the upstream notice the build pins");
});

function stub(bin, name, ...lines) {
  writeFileSync(join(bin, name), ["#!/usr/bin/env bash", ...lines, ""].join("\n"), { mode: 0o755 });
}

// The build, with a curl that records its arguments and writes `served`
// where -o points, into an output directory where an earlier build left a
// manifest. Only the preflight probes may run, never a Cargo build.
function build(served) {
  const work = mkdtempSync(join(tmpdir(), "rwkv build "));
  const bin = join(work, "bin");
  // A backslash makes GNU sha256sum escape filename-bearing output.
  const out = join(work, "out\\dir");
  mkdirSync(bin);
  mkdirSync(out);
  writeFileSync(join(out, "manifest.json"), "{}\n");
  writeFileSync(join(work, "served"), served);
  stub(bin, "curl",
    'printf "%s\\n" "$@" >"$STUB_ARGS"',
    'while [ $# -gt 0 ]; do [ "$1" = -o ] && cp "$STUB_SERVED" "$2"; shift; done');
  stub(bin, "rustc", '[[ $1 == --version || $1 == --target ]]');
  stub(bin, "cargo", '[[ $1 == --version ]]');
  const env = {
    PATH: `${bin}:${process.env.PATH}`, HOME: work,
    STUB_ARGS: join(work, "curl args"), STUB_SERVED: join(work, "served"),
  };
  return new Promise((resolve) => {
    execFile(script, [out], { env }, (error, stdout, stderr) => {
      const result = {
        code: error ? error.code : 0,
        stderr,
        args: existsSync(env.STUB_ARGS) ? readFileSync(env.STUB_ARGS, "utf8").trim().split("\n") : [],
        left: ["manifest.json", "weights.bin", "weights.bin.part", "engine.wasm"]
          .filter((name) => existsSync(join(out, name))),
      };
      rmSync(work, { recursive: true, force: true });
      resolve(result);
    });
  });
}

test("the build refuses weights other than the pinned file before it builds anything", async () => {
  const served = Buffer.from("ARWKVWEIGHTS8PC1 not the pinned weights");
  const { code, stderr, args, left } = await build(served);
  assert.notEqual(code, 0);
  assert.match(stderr, new RegExp(
    `weights hash mismatch: got ${sha256(served)}, want ${pinned("WEIGHTS_SHA256")}`));
  assert.ok(
    args.includes(`${pinned("UPSTREAM")}/${pinned("UPSTREAM_COMMIT")}/${pinned("WEIGHTS_PATH")}`),
    `curl ${args.join(" ")}`,
  );
  assert.deepEqual(left, [], "no manifest, weights or engine in the output");
});

// Exercise publication without a toolchain or download. The stand-in
// compiler emits its input verbatim, then changes the original checkout.
function publicationFixture(t) {
  const work = mkdtempSync(join(tmpdir(), "rwkv publication "));
  t.after(() => rmSync(work, { recursive: true, force: true }));
  const bin = join(work, "tools");
  const engine = join(work, "rwkv-engine");
  const out = join(engine, "dist");
  const source = join(engine, "src/lib.rs");
  mkdirSync(bin);
  mkdirSync(join(engine, "src"), { recursive: true });
  mkdirSync(out);
  for (const name of ["Cargo.toml", "Cargo.lock", "rust-toolchain.toml", "LICENSE", "NOTICE", "WEIGHTS-NOTICE.md"]) {
    writeFileSync(join(engine, name), read("rwkv-engine/" + name));
  }
  const original = "source at compile time";
  writeFileSync(source, original);
  writeFileSync(join(engine, "engine.wasm.sha256"), sha256(original));
  const build = join(bin, "build-rwkv-artifact");
  writeFileSync(build, text("tools/build-rwkv-artifact").replace(pinned("WEIGHTS_SHA256"), sha256("weights")),
    { mode: 0o755 });
  stub(bin, "rustc", "exit 0");
  stub(bin, "curl", 'printf weights >"$4"');
  mkdirSync(join(work, "registry/src/index/example-1"), { recursive: true });
  stub(bin, "cargo", "set -eu",
    'case "$1" in',
    "  --version) exit 0 ;;",
    '  tree) echo "example v1|MIT" ;;',
    '  build)',
    '    flock -n -s "$OUT" true && exit 41',
    '    flock -n -s "$CARGO_TARGET_DIR" true && exit 42',
    '    release="$CARGO_TARGET_DIR/wasm32-unknown-unknown/release"',
    '    mkdir -p "$release"',
    '    cp -f src/lib.rs "$release/rwkv_engine.wasm"',
    '    echo changed >"$SOURCE" ;;',
    '  run) [[ ! -e "$OUT/native-r.json" ]] || exit 43; echo native ;;',
    '  test) echo "test result: ok" ;;',
    '  *) exit 44 ;;',
    'esac');
  const env = { PATH: bin + ":" + process.env.PATH, CARGO_HOME: work, HOME: work, OUT: out, SOURCE: source };
  return { work, bin, engine, out, source, original, build, env };
}

test("only verified regular weights bypass curl", (t) => {
  const { work, bin, out, source, original, build, env } = publicationFixture(t);
  const weights = join(out, "weights.bin");
  const downloaded = join(work, "downloaded");
  stub(bin, "curl", 'touch "$HOME/downloaded"', 'printf weights >"$4"');
  function rebuild(expectDownload) {
    writeFileSync(source, original);
    rmSync(downloaded, { force: true });
    const result = spawnSync(build, [out], { env, encoding: "utf8", timeout: 10000 });
    assert.equal(result.status, 0, result.stderr);
    assert.equal(existsSync(downloaded), expectDownload);
    assert.ok(lstatSync(weights).isFile());
    assert.equal(readFileSync(weights, "utf8"), "weights");
  }

  writeFileSync(weights, "weights");
  rebuild(false);
  writeFileSync(weights, "wrong");
  rebuild(true);
  const target = join(work, "target-weights");
  writeFileSync(target, "weights");
  rmSync(weights);
  symlinkSync(target, weights);
  rebuild(true);
  assert.equal(readFileSync(target, "utf8"), "weights");
});

test("publication locks both directories and packages exactly the compiled source", (t) => {
  const { work, bin, engine, out, source, original, build, env } = publicationFixture(t);
  const result = spawnSync(build, [out], { env, encoding: "utf8", timeout: 10000 });
  assert.equal(result.status, 0, result.stderr);
  const bytes = name => readFileSync(join(out, name));
  assert.equal(bytes("engine.wasm").toString(), original);
  assert.equal(readFileSync(source, "utf8"), "changed\n");
  const archive = spawnSync("tar", ["-xOf", join(out, "rwkv-engine-source.tar"), "rwkv-engine/src/lib.rs"],
    { encoding: "utf8" });
  assert.equal(archive.stdout, original);
  const manifest = JSON.parse(bytes("manifest.json"));
  for (const name of ["LICENSE", "NOTICE", "THIRD-PARTY-LICENSES", "rwkv-engine-source.tar", "WEIGHTS-NOTICE.md"]) {
    assert.equal(manifest.files[name], sha256(bytes(name)), name);
  }
  assert.equal(manifest.engine.sha256, sha256(bytes("engine.wasm")));
  assert.equal(manifest.weights.sha256, sha256(bytes("weights.bin")));
  // A failed rebuild cannot overwrite the previously published binaries.
  const failed = spawnSync(build, [out], { env, encoding: "utf8", timeout: 10000 });
  assert.match(failed.stderr, /pinned in/);
  assert.equal(bytes("engine.wasm").toString(), original);
  assert.ok(!existsSync(join(out, "manifest.json")));
  assert.ok(!readdirSync(out).some(name => name.startsWith(".build.")));
  // The verification process and its build share one writer lock.
  writeFileSync(source, original);
  const verify = join(bin, "verify-rwkv");
  cpSync(new URL("tools/verify-rwkv", root), verify);
  stub(bin, "node",
    'flock -n -s "$OUT" true && exit 45',
    '[[ $(cat "$OUT/native-r.json") == native ]] || exit 46',
    'echo "ℹ skipped 0"', 'echo "ℹ todo 0"');
  stub(bin, "check-rwkv-build", "exit 0");
  mkdirSync(join(engine, "parity"));
  stub(join(engine, "parity"), "run.sh",
    '[[ $PARITY_DIR == "$HOME"/parity/* && -d "$PARITY_DIR" ]] || exit 47',
    'flock -n -s "$OUT" true && exit 48',
    'echo "$PARITY_DIR" >"$HOME/used"');
  const parent = join(work, "parity");
  const verified = spawnSync(verify, ["--release"], {
    env: { ...env, PARITY_DIR: parent }, encoding: "utf8", timeout: 10000,
  });
  assert.equal(verified.status, 0, verified.error?.message ?? verified.stderr);
  assert.ok(!existsSync(readFileSync(join(work, "used"), "utf8").trim()));
});

// Use a private fallback when another test is already using this cache.
function publicationTarget(t, work) {
  const fresh = join(work, "target");
  const parent = fileURLToPath(new URL("rwkv-engine/target", root));
  const target = join(parent, "publication-test");
  const lease = join(target, "in-use");
  try {
    if (realpathSync(parent) !== parent) return fresh;
    mkdirSync(target, { recursive: true, mode: 0o700 });
    const stat = lstatSync(target);
    if (!stat.isDirectory() || stat.uid !== process.getuid?.() || (stat.mode & 0o077)) return fresh;
    mkdirSync(lease);
  } catch (error) {
    if (["ENOENT", "EEXIST", "EACCES", "EROFS"].includes(error.code)) return fresh;
    throw error;
  }
  t.after(() => rmdirSync(lease));
  return target;
}

const weights = join(process.env.RWKV_ARTIFACT_DIR ?? fileURLToPath(new URL("rwkv-engine/dist/", root)), "weights.bin");
test("publication in a reused build directory", {
  skip: process.env.RWKV_ARTIFACT_OPTIONAL === "1" && !existsSync(weights),
}, async (t) => {
  const work = mkdtempSync(join(tmpdir(), "rwkv rebuild "));
  t.after(() => rmSync(work, { recursive: true, force: true }));
  const out = join(work, "dist");
  const target = publicationTarget(t, work);
  stub(work, "curl", 'while [ "$#" -gt 0 ]; do [ "$1" = -o ] && exec cp "$WEIGHTS" "$2"; shift; done', "exit 1");
  const run = (extra, dest = out) => spawnSync(script, [dest], {
    encoding: "utf8",
    env: {
      ...process.env, PATH: `${work}:${process.env.PATH}`, WEIGHTS: weights,
      CARGO_NET_OFFLINE: "true", CARGO_TARGET_DIR: target, ...extra,
    },
  });
  const complete = join(work, "complete");
  const built = run({}, complete);
  assert.equal(built.status, 0, built.stderr);
  const snapshot = (dir = out) => Object.fromEntries(readdirSync(dir).map(name =>
    [name, sha256(readFileSync(join(dir, name)))]));
  const before = snapshot(complete);
  assert.ok(before["manifest.json"]);
  assert.equal(before["engine.wasm"], text("rwkv-engine/engine.wasm.sha256").trim());
  t.beforeEach(() => cpSync(complete, out, { recursive: true }));
  t.afterEach(() => rmSync(out, { recursive: true, force: true }));

  await t.test("a refused environment leaves the complete build untouched", () => {
    const refused = run({ CARGO_PROFILE_RELEASE_OPT_LEVEL: "s" });
    assert.equal(refused.status, 1);
    assert.match(refused.stderr, /refusing to build with CARGO_PROFILE_RELEASE_OPT_LEVEL/);
    assert.deepEqual(snapshot(), before);
  });

  await t.test("a host without GNU tar leaves the complete build untouched", (t) => {
    stub(work, "tar", 'echo "bsdtar"');
    t.after(() => rmSync(join(work, "tar")));
    const refused = run();
    assert.equal(refused.status, 1, refused.stderr);
    assert.match(refused.stderr, /needs GNU tar/);
    assert.deepEqual(snapshot(), before);
  });

  await t.test("a failed toolchain probe preserves the previous build", (t) => {
    stub(work, "rustc", "exit 41");
    t.after(() => rmSync(join(work, "rustc")));
    const refused = run();
    assert.equal(refused.status, 41, refused.stderr);
    assert.deepEqual(snapshot(), before);
  });

  await t.test("a missing wasm target leaves new and existing output paths untouched", (t) => {
    const sysroot = join(work, "empty sysroot");
    mkdirSync(sysroot);
    stub(work, "rustc", 'export PATH="$ORIGINAL_PATH"', 'exec rustc --sysroot "$EMPTY_SYSROOT" "$@"');
    t.after(() => rmSync(join(work, "rustc")));
    const env = { ORIGINAL_PATH: process.env.PATH, EMPTY_SYSROOT: sysroot };
    writeFileSync(join(out, ".manifest.123456"), "");
    const prior = snapshot();
    const refused = run(env);
    assert.deepEqual(snapshot(), prior);
    assert.notEqual(refused.status, 0);
    assert.match(refused.stderr, /wasm32-unknown-unknown/);
    const fresh = join(work, "fresh");
    assert.notEqual(run(env, fresh).status, 0);
    assert.ok(!existsSync(fresh));
  });

  // Reuse the verified engine, but let Cargo resolve the real license tree.
  function republish(extra) {
    const bin = mkdtempSync(join(work, "bin-"));
    stub(bin, "cargo", "set -eu",
      'case "$1" in',
      '  --version|tree) PATH="$ORIGINAL_PATH" exec cargo "$@" ;;',
      '  build)',
      '    release="$CARGO_TARGET_DIR/wasm32-unknown-unknown/release"',
      '    mkdir -p "$release"',
      '    cp -f "$BUILT_ENGINE" "$release/rwkv_engine.wasm" ;;',
      '  *) exit 1 ;;',
      'esac');
    return run({
      PATH: `${bin}:${work}:${process.env.PATH}`, ORIGINAL_PATH: process.env.PATH,
      BUILT_ENGINE: join(complete, "engine.wasm"), ...extra,
    });
  }

  await t.test("a rebuild sweeps abandoned manifests only in its output directory", () => {
    const nested = join(out, "nested");
    mkdirSync(nested);
    const stale = ".manifest.aB12cd";
    for (const dir of [out, nested, work]) writeFileSync(join(dir, stale), "");
    writeFileSync(join(out, ".manifest.654321"), "partial");
    const rebuilt = republish();
    assert.equal(rebuilt.status, 0, rebuilt.stderr);
    assert.deepEqual(readdirSync(out).filter(name => name.startsWith(".manifest.")), []);
    for (const dir of [nested, work]) assert.ok(existsSync(join(dir, stale)));
    assert.equal(sha256(readFileSync(join(out, "manifest.json"))), before["manifest.json"]);
    assert.equal(sha256(readFileSync(join(out, "THIRD-PARTY-LICENSES"))), before["THIRD-PARTY-LICENSES"]);
  });

  await t.test("a failed manifest allocation cleans up the path it returned", (t) => {
    stub(work, "mktemp", 'PATH="$ORIGINAL_PATH" mktemp "$@" || exit 1', "exit 42");
    t.after(() => rmSync(join(work, "mktemp")));
    const failed = republish();
    assert.equal(failed.status, 42, failed.stderr);
    assert.deepEqual(readdirSync(out).filter(name => name.startsWith(".manifest.")), []);
    assert.deepEqual(snapshot(), before);
  });

  await t.test("failure to hash the new manifest leaves no published manifest", () => {
    stub(work, "sha256sum",
      'export PATH="$ORIGINAL_PATH"',
      'hash=$(if command -v sha256sum >/dev/null; then sha256sum; else shasum -a 256; fi) || exit 1',
      '[[ $hash == "$FAIL_DIGEST "* ]] && exit 42',
      'echo "$hash"');
    const failed = republish({ FAIL_DIGEST: before["manifest.json"] });
    assert.equal(failed.status, 42, failed.stderr);
    assert.ok(!existsSync(join(out, "manifest.json")));
    assert.deepEqual(readdirSync(out).filter(name => name.startsWith(".manifest.")), []);
  });
});
