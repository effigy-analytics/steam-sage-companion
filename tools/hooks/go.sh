#!/usr/bin/env bash
# Effigy canonical gofmt / go vet wrapper for the Go pre-commit stack (go.yaml).
# Copy to the repo as tools/hooks/go.sh (mode 0755).
#
# Usage (from a local hook; pre-commit appends staged .go file names):
#   tools/hooks/go.sh fmt <file>...  # gofmt -w on unformatted files (fails on rewrite)
#   tools/hooks/go.sh vet <file>...  # go vet ./... once per touched Go module root
set -uo pipefail

mode=${1:-}
shift || true
case "$mode" in
  fmt) tool=gofmt ;;
  vet) tool=go ;;
  *)
    echo "usage: $0 fmt|vet <file>..." >&2
    exit 2
    ;;
esac

if ! command -v "$tool" >/dev/null 2>&1; then
  echo "SKIPPED: $tool not installed (CI's Go job still enforces)"
  exit 0
fi

if [ "$#" -eq 0 ]; then
  exit 0
fi

if [ "$mode" = fmt ]; then
  unformatted=$(gofmt -l "$@")
  if [ -n "$unformatted" ]; then
    echo "Reformatting Go files with gofmt:"
    echo "$unformatted"
    gofmt -w "$@"
    exit 1
  fi
  exit 0
fi

find_mod_root() {
  local dir
  dir=$(dirname -- "$1")
  while [ "$dir" != "." ] && [ "$dir" != "/" ]; do
    if [ -f "$dir/go.mod" ]; then
      echo "$dir"
      return 0
    fi
    dir=$(dirname -- "$dir")
  done
  if [ -f "go.mod" ]; then
    echo "."
    return 0
  fi
  return 1
}

mods=$(
  for file in "$@"; do
    find_mod_root "$file" || true
  done | sort -u
)

status=0
while IFS= read -r mod; do
  [ -n "$mod" ] || continue
  if ! (cd "$mod" && go vet ./...); then
    echo "FAILED: go vet in $mod"
    status=1
  fi
done <<<"$mods"
exit "$status"
