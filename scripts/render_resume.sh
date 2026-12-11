#!/usr/bin/env bash
set -eu
shopt -s nullglob
export LC_ALL=C

if ! command -v pdftoppm >/dev/null 2>&1; then
    echo 'pdftoppm is required. Install Poppler with brew install poppler on macOS.' >&2
    exit 1
fi

documents_dir="$(cd -- "$(dirname -- "$0")/../assets/documents" && pwd)"
staging_dir="$(mktemp -d "$documents_dir/.resume-render.XXXXXXXX")"
trap 'rm -rf -- "$staging_dir"' EXIT

pdftoppm -scale-to 1800 -png "$documents_dir/Ryan Hollis Resume.pdf" "$staging_dir/page"

pages=("$staging_dir"/page-*.png)
if (( ${#pages[@]} == 0 )); then
    echo 'The PDF rendered no pages.' >&2
    exit 1
fi

page_number=1
for page in "${pages[@]}"; do
    mv -f -- "$page" "$documents_dir/resume-page-$page_number.png"
    page_number=$((page_number + 1))
done

printf 'Rendered %d résumé page(s) in %s\n' "${#pages[@]}" "$documents_dir"
