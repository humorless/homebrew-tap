#!/usr/bin/env bash
# Find the newest kmet-agent release that has a given zip.
#
# Usage: scripts/find-zip.sh NAME SUFFIX [vX.Y.Z]
#
# Looks for NAME-<version>-SUFFIX.zip, starting at the given release (default:
# the latest) and going back, because some releases lack some zips. Prints the
# version and the zip's sha256. Needs gh and jq; downloads nothing.
set -euo pipefail

repo="kmetia/kmet-agent"
name="$1"
suffix="$2"

if [[ $# -gt 2 ]]; then
  tag="$3"
  [[ "$tag" == v* ]] || tag="v$tag"
else
  tag="$(gh api "repos/$repo/releases/latest" --jq .tag_name)"
fi

found="$(gh api "repos/$repo/releases?per_page=100" | jq -r --arg tag "$tag" --arg name "$name" --arg suffix "$suffix" '
  map(select(.tag_name == $tag or ((.draft or .prerelease) | not)))
  | (map(.tag_name) | index($tag)) as $start
  | if $start == null then empty else .[$start:][] end
  | (.tag_name | ltrimstr("v")) as $version
  | .assets[]
  | select(.name == "\($name)-\($version)-\($suffix).zip")
  | select((.digest // "") | startswith("sha256:"))
  | "\($version) \(.digest | ltrimstr("sha256:"))"' | sed -n 1p)"
if [[ -z "$found" ]]; then
  echo "find-zip: no release up to $tag has a $name $suffix zip with a sha256 digest" >&2
  exit 1
fi
if [[ "${found%% *}" != "${tag#v}" ]]; then
  echo "find-zip: $tag has no $name $suffix zip; using v${found%% *}" >&2
fi
echo "$found"
