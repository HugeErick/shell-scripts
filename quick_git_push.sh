#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <commit-message>" >&2
  exit 1
fi

GH_TOKEN=$(grep -Po '^GITHUB-DEVSETTINGS-TOKEN=\K.*' ~/keys)
export GH_TOKEN

if [[ -z "$GH_TOKEN" ]]; then
  echo "Err: token not found" >&2
  exit 1
fi

git add -A
git commit -m "$1"

git -c credential.helper= \
    -c credential.helper='!f(){ echo username=x-access-token; echo "password=$GH_TOKEN"; }; f' \
    push
