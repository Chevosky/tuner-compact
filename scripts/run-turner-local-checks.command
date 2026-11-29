#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$ROOT"

fail(){ printf 'Error: %s\n' "$*" >&2; exit 1; }
[[ "$(uname -s)" == "Darwin" ]] || fail "Turner se valida en macOS."
[[ "$(uname -m)" == "x86_64" ]] || fail "La candidata Turner actual requiere un Mac Intel."
command -v node >/dev/null || fail "Falta Node para las pruebas de metadata/release."
command -v python3 >/dev/null || fail "Falta Python 3 para las pruebas del puente r3."
command -v rustup >/dev/null || fail "Falta rustup."
rustup run 1.96.0 rustc --version >/dev/null 2>&1 || fail "Falta Rust 1.96.0."
rustup target list --toolchain 1.96.0 --installed | grep -Fx x86_64-apple-darwin >/dev/null || fail "Falta target x86_64-apple-darwin."

node scripts/test-compact-release.mjs
python3 scripts/test-turner-r3-bridge.py
rustup run 1.96.0 cargo test --locked -p audio-input -p guitar-tuner-egui

marker="$(mktemp "${TMPDIR:-/tmp}/turner-local-check.XXXXXX")"
trap 'rm -f "$marker"' EXIT
bash scripts/build-compact-macos.command

candidates=()
while IFS= read -r candidate; do
  candidates[${#candidates[@]}]="$candidate"
done < <(find "$ROOT/compact-builds" -mindepth 1 -maxdepth 1 -type d -newer "$marker" -print)
[[ "${#candidates[@]}" -eq 1 ]] || fail "No se pudo identificar de forma única el paquete recién construido."
artifact="${candidates[0]}"
zip="$(find "$artifact" -maxdepth 1 -type f -name 'Turner-v*-macos-x86_64.app.zip' -print)"
[[ -n "$zip" && "$(printf '%s\n' "$zip" | wc -l | tr -d ' ')" == "1" ]] || fail "Paquete Turner ambiguo o ausente."
macho="$artifact/Turner.app/Contents/MacOS/guitar-tuner-egui"
[[ -x "$macho" ]] || fail "Falta el ejecutable recién construido."

TUNER_QA_RELEASE_ZIP="$zip" TUNER_QA_RELEASE_MACHO="$macho" \
  rustup run 1.96.0 cargo test --locked -p guitar-tuner-egui \
  updates::tests::real_release_fixture_when_explicitly_provided -- --exact

printf 'Turner local QA PASS: %s\n' "$artifact"
