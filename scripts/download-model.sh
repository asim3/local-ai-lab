#!/usr/bin/env bash
# Download one set of model files from scripts/models.txt into models/ (git-ignored) and check each SHA-256.
# Usage: scripts/download-model.sh <set>, such as qwen2.5-7b-q4
set -euo pipefail

cd "$(dirname "$0")/.."
set_name=${1:?usage: $0 <set>; the sets are in scripts/models.txt}
mkdir -p models

found=0
while read -r name file sha url; do
    [ "$name" = "$set_name" ] || continue
    found=1
    if [ -f "models/$file" ] && echo "$sha  models/$file" | sha256sum --check --quiet 2>/dev/null; then
        echo "ok, already here: models/$file"
        continue
    fi
    curl -L --fail --retry 3 -C - -o "models/$file.part" "$url"
    echo "$sha  models/$file.part" | sha256sum --check --quiet \
        || { rm -f "models/$file.part"; echo "SHA-256 mismatch: $file, deleted" >&2; exit 1; }
    mv "models/$file.part" "models/$file"
    echo "ok: models/$file"
done < <(grep -v '^\s*\(#\|$\)' scripts/models.txt)

[ "$found" = 1 ] || { echo "no set named $set_name in scripts/models.txt" >&2; exit 1; }
