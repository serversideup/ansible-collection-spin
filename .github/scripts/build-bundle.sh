#!/bin/bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 OUTPUT_DIR (must be empty and outside of this repository)" >&2
  exit 1
fi

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
mkdir -p "$1"
output_dir="$(cd "$1" && pwd)"

if [[ "$output_dir/" == "$repo_root/"* ]]; then
  echo "OUTPUT_DIR must be outside of the repository, or it would be packed into the collection." >&2
  exit 1
fi

if [[ -n "$(ls -A "$output_dir")" ]]; then
  echo "OUTPUT_DIR must be empty: ${output_dir}" >&2
  exit 1
fi

version="$(awk '/^version:/ {print $2; exit}' "${repo_root}/galaxy.yml")"
collection_archive="serversideup-spin-${version}.tar.gz"
bundle_name="serversideup-spin-${version}-bundle"
bundle_dir="${output_dir}/${bundle_name}"

ansible-galaxy collection download \
  --requirements-file "${repo_root}/requirements.yml" \
  --no-deps \
  --download-path "$bundle_dir"

# Ansible generates this file without our own collection in it, so installing from it would be incomplete.
rm "${bundle_dir}/requirements.yml"

ansible-galaxy collection build "$repo_root" --output-path "$output_dir"
cp "${output_dir}/${collection_archive}" "$bundle_dir/"

tar -czf "${output_dir}/${bundle_name}.tar.gz" -C "$output_dir" "$bundle_name"

cd "$output_dir"
sha256sum "$collection_archive" "${bundle_name}.tar.gz" > SHA256SUMS
