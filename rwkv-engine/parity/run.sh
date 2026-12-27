#!/usr/bin/env bash
# Runs the fork's own RWKV runtime at the pinned commit on the fixtures,
# writing its numbers to PARITY_DIR/reference-r.json, and runs this crate's
# tests against them. Then compares them with the committed golden,
# tests/fixtures/reference-r.json: identical passes; different fails, unless
# --replace is given, which copies them over the golden after the tests pass.
# Needs git, protoc, and the pinned weights from tools/build-rwkv-artifact.
# The fork pins its own toolchain; FORK_TOOLCHAIN overrides it for the fork
# build only.
set -euo pipefail

UPSTREAM=https://github.com/JSchoreels/anki
UPSTREAM_COMMIT=17c63ab7f985b11c013dc02b35d8606b5bb0a586 # tag 26.09.4+fsrs7.build.115

replace=
case ${1:-} in
  --replace) replace=1 ;;
  '') ;;
  *) echo "usage: parity/run.sh [--replace]" >&2; exit 2 ;;
esac

engine=$(cd "$(dirname "$0")/.." && pwd)
work=${PARITY_DIR:-$engine/dist/parity}
case $work in /*) ;; *) work=$PWD/$work ;; esac
fork=$work/anki
weights=${RWKV_WEIGHTS:-$engine/dist/weights.bin}
case $weights in /*) ;; *) weights=$PWD/$weights ;; esac
fixtures=$engine/tests/fixtures
golden=$fixtures/reference-r.json

sha256() {
  if command -v sha256sum >/dev/null; then sha256sum; else shasum -a 256; fi <"$1" | cut -d' ' -f1
}
want=$(sed -n 's/^WEIGHTS_SHA256=//p' "$engine/../tools/build-rwkv-artifact")
got=$(sha256 "$weights")
if [ "$got" != "$want" ]; then
  echo "$weights has SHA-256 $got, not the pinned weights $want" >&2
  exit 1
fi

mkdir -p "$work"
# A path containing a new directory followed by .. can alias the fixtures
# only once mkdir has created that directory.
if [[ $work -ef $fixtures ]]; then
  echo "PARITY_DIR must not be the golden fixtures directory" >&2
  exit 2
fi

reference=rslib/src/bin/seer_rwkv_reference.rs
submodules=(ftl/core-repo ftl/qt-repo)
require_clean_fork() {
  local path changes hidden
  # The parent's status alone omits ignored inputs inside submodules.
  for path in . "${submodules[@]}"; do
    [[ $path == . || -e "$fork/$path/.git" ]] || continue
    # status skips assume-unchanged (lowercase) and skip-worktree (S) entries.
    hidden=$(git -C "$fork/$path" ls-files -v | LC_ALL=C sed -n '/^[a-zS] /p')
    if [ -n "$hidden" ]; then
      printf 'Git cannot verify all tracked files in %s/%s:\n%s\n' "$fork" "$path" "$hidden" >&2
      exit 1
    fi
    changes=$(git -C "$fork/$path" status --porcelain --untracked-files=all --ignored --ignore-submodules=none)
    [ -n "$changes" ] || continue
    # A previous run may have installed just this bin. Never overwrite edits.
    if [[ $path == . && ( $changes == "?? $reference" || $changes == "!! $reference" ) &&
          -f "$fork/$reference" && ! -L "$fork/$reference" ]] &&
      cmp -s "$engine/parity/reference.rs" "$fork/$reference"; then
      continue
    fi
    printf 'Refusing local changes in %s/%s; use a clean PARITY_DIR:\n%s\n' "$fork" "$path" "$changes" >&2
    exit 1
  done
}

# Check before switching commits or updating submodules, then check the
# actual inputs to Cargo. A fresh --no-checkout clone has no worktree yet.
if [ -e "$fork/.git" ]; then
  require_clean_fork
else
  git clone --quiet --filter=blob:none --no-checkout "$UPSTREAM" "$fork"
fi
git -C "$fork" checkout --quiet --no-overwrite-ignore "$UPSTREAM_COMMIT"
git -C "$fork" submodule update --quiet --init --checkout --depth 1 "${submodules[@]}"
require_clean_fork

# Replace stale output links rather than truncating their targets.
rm -f "$work/plan.json" "$work/reference-r.json.part"
(cd "$engine" && cargo run --quiet --locked --release --example plan -- "$fixtures/revlog.json") \
  >"$work/plan.json"

# A bin, not an example: examples pull in the fork's dev-dependencies.
if [ ! -e "$fork/$reference" ]; then
  (set -C; cat "$engine/parity/reference.rs" >"$fork/$reference")
fi
rm -f "$work/reference-r.json"
(
  cd "$fork"
  if [ -n "${FORK_TOOLCHAIN:-}" ]; then export RUSTUP_TOOLCHAIN=$FORK_TOOLCHAIN; fi
  PROTOC=${PROTOC:-$(command -v protoc)} CARGO_TARGET_DIR=$work/target \
    cargo run --quiet --locked --release -p anki --bin seer_rwkv_reference -- \
    "$weights" "$work/plan.json" "$fixtures/cases.json"
) >"$work/reference-r.json.part"
mv -f "$work/reference-r.json.part" "$work/reference-r.json"

(cd "$engine" && RWKV_WEIGHTS=$weights RWKV_REFERENCE=$work/reference-r.json \
  cargo test --locked --release -- --nocapture)

if cmp -s "$work/reference-r.json" "$golden"; then
  echo "the fork's numbers equal the committed golden"
elif [ -n "$replace" ]; then
  require_clean_fork
  cp -f "$work/reference-r.json" "$golden"
  echo "replaced $golden"
else
  echo "the fork's numbers differ from $golden; rerun with --replace to keep them" >&2
  exit 1
fi
