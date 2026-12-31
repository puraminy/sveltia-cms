#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
output="${1:-"$repo_root/../sveltia-cms-5.26.1-dastyarsaz.tgz"}"
output_dir="$(dirname "$output")"
staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT

if [[ ! -f "$repo_root/package/npm/index.js" ]]; then
  echo "Run pnpm build before packaging the Dastyarsaz release." >&2
  exit 1
fi

for path in package.json README.md LICENSE.txt main.d.ts types schema locales services npm; do
  cp -a "$repo_root/package/$path" "$staging/"
done

# Dastyarsaz consumes the npm ESM package. Source maps and the standalone CDN bundles are not
# needed by Astro and account for most of the full release archive.
find "$staging/npm" -type f -name '*.map' -delete
mkdir -p "$output_dir"
npm pack --ignore-scripts --pack-destination "$staging" "$staging" >/dev/null
mv "$staging/sveltia-cms-5.26.1.tgz" "$output"
printf 'Created %s (%s bytes)\n' "$output" "$(wc -c < "$output" | tr -d ' ')"
