#!/usr/bin/env bash

set -euo pipefail

poor_obfuscation=$(grep -Po '^GITHUB-DEVSETTINGS-TOKEN=\K.*' ~/keys)

if [[ -z "$poor_obfuscation" ]]; then
  echo "Err: poor_obfuscation not found" >&2
  exit 1
fi

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <commit-message>" >&2
  exit 1
fi

git add .
git commit -m "$1"

printf 'protocol=https\nhost=github.com\nusername=x-token\npassword=%s\n\n' \ "$poor_obfuscation" | git credential approve

# the following asks for two args where the first one can be whatever and the second one is poor_obfuscation
git push
