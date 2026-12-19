#!/usr/bin/env bash
# Render every .drawio source under this directory: module diagrams (oci/) go
# to exports/, env topologies (envs/<env>/) next to their source.
#
#   ./export.sh              # all diagrams, svg
#   ./export.sh png          # all diagrams, png
#   ./export.sh svg oci/network-module.drawio
#
set -euo pipefail

cd "$(dirname "$0")"

FORMAT="${1:-svg}"
shift || true

DRAWIO="${DRAWIO_BIN:-drawio}"
if ! command -v "$DRAWIO" >/dev/null 2>&1; then
  MAC_BIN="/Applications/draw.io.app/Contents/MacOS/draw.io"
  if [[ -x "$MAC_BIN" ]]; then
    DRAWIO="$MAC_BIN"
  else
    echo "draw.io CLI not found." >&2
    echo "Install it with: brew install --cask drawio" >&2
    echo "Or point DRAWIO_BIN at the binary." >&2
    exit 1
  fi
fi

mkdir -p exports

if [[ $# -gt 0 ]]; then
  files=("$@")
else
  # shellcheck disable=SC2207
  files=($(find . -name '*.drawio' -not -name '_template.drawio' | sort))
fi

if [[ ${#files[@]} -eq 0 ]]; then
  echo "No .drawio files found."
  exit 0
fi

for f in "${files[@]}"; do
  f="${f#./}"
  if [[ "$f" == envs/* ]]; then
    # one folder per environment: the render sits next to its source
    out="${f%.drawio}.${FORMAT}"
  else
    out="exports/$(basename "${f%.drawio}").${FORMAT}"
  fi
  echo "  ${f} -> ${out}"
  "$DRAWIO" -x -f "$FORMAT" --scale 2 -o "$out" "$f" >/dev/null 2>&1
done

echo "Done. ${#files[@]} diagram(s) rendered."
