#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p sources
# Clone only. Never run upstream installers or contact the iPad.
for spec in \
  'orchard https://github.com/OrchardLinux/orchard.git' \
  'orchard-tools https://github.com/OrchardLinux/tools.git' \
  'cascadia https://github.com/rzxvx/Project-Cascadia.git'; do
  read -r name url <<< "$spec"
  if [[ -d "sources/$name/.git" ]]; then
    echo "$name già presente, nessun aggiornamento automatico."
  elif [[ -e "sources/$name" ]]; then
    echo "Percorso già presente: sources/$name" >&2
    exit 1
  else
    git clone --depth 1 "$url" "sources/$name"
  fi
  printf '%s %s\n' "$name" "$(git -C "sources/$name" rev-parse HEAD)" 
done
