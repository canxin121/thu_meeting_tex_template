#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tools_dir="$root_dir/.tools/tectonic"
local_bin="$tools_dir/tectonic"

if command -v tectonic >/dev/null 2>&1; then
  command -v tectonic
  exit 0
fi

if [[ -x "$local_bin" ]]; then
  echo "$local_bin"
  exit 0
fi

for bin in curl tar; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    echo "Error: missing dependency: $bin" >&2
    exit 1
  fi
done

uname_s="$(uname -s)"
uname_m="$(uname -m)"

case "$uname_s" in
  Linux) os="unknown-linux-gnu" ;;
  Darwin) os="apple-darwin" ;;
  *)
    echo "Error: unsupported OS: $uname_s" >&2
    exit 1
    ;;
esac

case "$uname_m" in
  x86_64|amd64) arch="x86_64" ;;
  aarch64|arm64) arch="aarch64" ;;
  *)
    echo "Error: unsupported architecture: $uname_m" >&2
    exit 1
    ;;
esac

version="0.15.0"
target="${arch}-${os}"
asset="tectonic-${version}-${target}.tar.gz"
url="https://github.com/tectonic-typesetting/tectonic/releases/download/tectonic%40${version}/${asset}"

mkdir -p "$tools_dir"
tmp_dir="$(mktemp -d)"
cleanup() { rm -r "$tmp_dir" 2>/dev/null || true; }
trap cleanup EXIT

echo "Downloading tectonic ${version} (${target})..." >&2
curl -L "$url" -o "$tmp_dir/tectonic.tar.gz"
tar -xzf "$tmp_dir/tectonic.tar.gz" -C "$tmp_dir"

if [[ ! -f "$tmp_dir/tectonic" ]]; then
  echo "Error: unexpected archive layout; missing 'tectonic' binary." >&2
  exit 1
fi

install -m 0755 "$tmp_dir/tectonic" "$local_bin"
echo "$local_bin"
