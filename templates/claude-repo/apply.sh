#!/bin/bash
# Copy the template into a repo without overwriting anything that already exists.
set -e
src="$(cd "$(dirname "$0")" && pwd)"
dst="${1:?usage: apply.sh /path/to/repo}"
cd "$src"
find . -type f ! -name apply.sh ! -name migrate.sh ! -name README.md ! -name transform_claude_md.py | while read -r f; do
  f="${f#./}"
  if [ -e "$dst/$f" ]; then
    echo "keep   $f"
  else
    mkdir -p "$dst/$(dirname "$f")"
    cp -p "$f" "$dst/$f"
    echo "add    $f"
  fi
done
