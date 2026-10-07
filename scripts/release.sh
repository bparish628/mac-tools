#!/bin/bash
# Usage: scripts/release.sh <version>
# Builds every tool stamped with <version>, tags v<version>, and publishes a GitHub release with the zips.
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${1:?Usage: scripts/release.sh <version>}"
TAG="v$VERSION"

if [[ -n "$(git status --porcelain)" ]]; then
  echo "Working tree is dirty. Commit or stash first." >&2
  exit 1
fi

rm -rf build
VERSION="$VERSION" scripts/build.sh

git tag "$TAG"
git push origin "$TAG"
gh release create "$TAG" build/*.zip --title "$TAG" --generate-notes
