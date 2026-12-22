#!/bin/bash
# usage: ./release.sh X.Y.Z      publishes GitHub release agent-vX.Y.Z from the current commit
# Also builds Study-Agent.zip (the download button in the README) and attaches it to the release.
# Needs: the [X.Y.Z] section in CHANGELOG.md, a clean tree, the commit pushed, the gh CLI. DRY_RUN=1 builds and checks the zip, publishes nothing.
set -eu
V="${1:-}"; HERE="$(cd "$(dirname "$0")" && pwd)"
case "$V" in [0-9]*.[0-9]*.[0-9]*) ;; *) echo "usage: $0 X.Y.Z"; exit 2;; esac
case "$V" in *[!0-9.]*) echo "version must be digits and dots"; exit 2;; esac
TAG="agent-v$V"
cd "$HERE"
stop() { echo "$1"; [ "${DRY_RUN:-}" = 1 ] || exit 1; } # a dry run only mentions it
[ -z "$(git status --porcelain --untracked-files=no)" ] || stop "working tree not clean: commit first"
SHA="$(git rev-parse HEAD)"; P="$(git rev-parse --show-prefix)"; P="${P%/}" # this folder inside the repository (empty at the top)
git fetch --quiet origin
git branch -r --contains "$SHA" 2>/dev/null | grep -q . || stop "commit $SHA is not pushed: git push first"
! git rev-parse -q --verify "refs/tags/$TAG" >/dev/null || stop "tag $TAG already exists"
NOTES="$(awk -v v="$V" '$0 ~ "^## \\[" v "\\]" {f=1; next} f && /^## \[/ {exit} f' CHANGELOG.md)"
[ -n "$(printf '%s' "$NOTES" | tr -d '[:space:]')" ] || { echo "CHANGELOG.md has no [$V] section: rename [Unreleased] to [$V] - $(date +%F) and add a new empty [Unreleased]"; exit 1; }
REPO="$(git remote get-url origin | sed -E 's#(\.git)?$##; s#.*github\.com[:/]##')"
# the download: folder "Study Agent" (app, scripts, guides) with the version inside
TOP="$(git rev-parse --show-toplevel)" # git archive must run at the top: inside a subfolder it silently packs nothing
BUILD="$(mktemp -d)"; trap 'rm -rf "$BUILD"' EXIT
( cd "$BUILD" && mkdir x && git -C "$TOP" archive --format=tar --prefix="Study Agent/" "$SHA:$P" | tar -x -C x && printf '%s' "$V" > "x/Study Agent/RELEASE_VERSION" && cd x && zip -qr -X ../Study-Agent.zip "Study Agent" && cd .. && { shasum -a 256 Study-Agent.zip 2>/dev/null || sha256sum Study-Agent.zip; } > Study-Agent.zip.sha256 )
[ -s "$BUILD/Study-Agent.zip" ] || { echo "could not build Study-Agent.zip (zip installed?)"; exit 1; }
# unpack the finished zip and compare it with the repository: every file must be there, unchanged
mkdir "$BUILD/check" && unzip -q "$BUILD/Study-Agent.zip" -d "$BUILD/check"
N=0; while IFS= read -r -d '' f; do
  [ "$(git hash-object --no-filters "$BUILD/check/Study Agent/$f" 2>/dev/null)" = "$(git rev-parse "$SHA:./$f")" ] || { echo "Study-Agent.zip is wrong: $f is missing or different. Nothing was published."; exit 1; }
  N=$((N + 1))
done < <(git ls-files -z)
[ "$N" -gt 20 ] || { echo "Study-Agent.zip has only $N files. Nothing was published."; exit 1; }
echo "Release $TAG of $REPO at ${SHA:0:7}: Study-Agent.zip has all $N files"; printf '%s\n' "$NOTES"
[ "${DRY_RUN:-}" = 1 ] && { echo "(dry run, nothing published)"; exit 0; }
gh api -X POST "repos/$REPO/releases" -f tag_name="$TAG" -f target_commitish="$SHA" -f name="Study agent $V" -f body="$NOTES" --jq '.html_url'
gh release upload "$TAG" "$BUILD/Study-Agent.zip" "$BUILD/Study-Agent.zip.sha256" --clobber --repo "$REPO"
echo "Download link: https://github.com/$REPO/releases/latest/download/Study-Agent.zip"
