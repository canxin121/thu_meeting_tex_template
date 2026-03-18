#!/usr/bin/env bash
set -euo pipefail

template_pptx="${1:-../thu_meeting/templates/template_research.pptx}"
out_dir="${2:-assets}"

if [[ ! -f "$template_pptx" ]]; then
  echo "Error: template PPTX not found: $template_pptx" >&2
  exit 1
fi

for bin in unzip soffice convert; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    echo "Error: missing dependency: $bin" >&2
    exit 1
  fi
done

mkdir -p "$out_dir"

tmp_dir="$(mktemp -d)"
cleanup() { rm -r "$tmp_dir" 2>/dev/null || true; }
trap cleanup EXIT

unzip -p "$template_pptx" ppt/media/image1.emf > "$tmp_dir/image1.emf"
unzip -p "$template_pptx" ppt/media/image2.emf > "$tmp_dir/image2.emf"

# EMF -> PDF via LibreOffice (headless)
soffice --headless --norestore --convert-to pdf --outdir "$tmp_dir" \
  "$tmp_dir/image1.emf" "$tmp_dir/image2.emf" >/dev/null 2>&1

# PDF -> tightly-cropped PNG (keeps alpha if present)
convert -density 300 "$tmp_dir/image1.pdf" -trim +repage "$out_dir/thu_logo_left.png"
convert -density 300 "$tmp_dir/image2.pdf" -trim +repage "$out_dir/thu_logo_mark.png"

echo "Wrote:"
echo "  $out_dir/thu_logo_left.png"
echo "  $out_dir/thu_logo_mark.png"
