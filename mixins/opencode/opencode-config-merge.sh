#!/bin/bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "usage: opencode-config-merge <fragment.json>" >&2
  exit 2
fi

fragment=$1
cfg=/config/.config/opencode/opencode.json

[ -r "$fragment" ] || { echo "fragment not readable: $fragment" >&2; exit 1; }

install -d -m 0755 -o agent -g agent "$(dirname "$cfg")"
if [ ! -s "$cfg" ]; then
  printf '{}\n' > "$cfg"
fi

tmp=$(mktemp "$cfg.XXXXXX")
trap 'rm -f "$tmp"' EXIT

# jq's object multiplication is a recursive merge, so separate mixins can
# contribute distinct model/provider/mcp keys without replacing each other.
jq -s '.[0] * .[1]' "$cfg" "$fragment" > "$tmp"
cat "$tmp" > "$cfg"
chown agent:agent "$cfg"
chmod 0644 "$cfg"