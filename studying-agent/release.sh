#!/bin/bash
# usage: ./release.sh X.Y.Z      publishes GitHub release agent-vX.Y.Z from the current commit
# Needs: the [X.Y.Z] section in CHANGELOG.md, a clean tree, the commit pushed, the gh CLI. DRY_RUN=1 only prints.
set -eu
V="${1:-}"; HERE="$(cd "$(dirname "$0")" && pwd)"
case "$V" in [0-9]*.[0-9]*.[0-9]*) ;; *) echo "usage: $0 X.Y.Z"; exit 2;; esac
case "$V" in *[!0-9.]*) echo "version must be digits and dots"; exit 2;; esac
TAG="agent-v$V"
cd "$HERE"
[ -z "$(git status --porcelain)" ] || { echo "working tree not clean: commit first"; exit 1; }
SHA="$(git rev-parse HEAD)"
git fetch --quiet origin
git branch -r --contains "$SHA" 2>/dev/null | grep -q . || { echo "commit $SHA is not pushed: git push first"; exit 1; }
git rev-parse -q --verify "refs/tags/$TAG" >/dev/null && { echo "tag $TAG already exists"; exit 1; }
NOTES="$(awk -v v="$V" '$0 ~ "^## \\[" v "\\]" {f=1; next} f && /^## \[/ {exit} f' CHANGELOG.md)"
[ -n "$(printf '%s' "$NOTES" | tr -d '[:space:]')" ] || { echo "CHANGELOG.md has no [$V] section: rename [Unreleased] to [$V] - $(date +%F) and add a new empty [Unreleased]"; exit 1; }
REPO="$(git remote get-url origin | sed -E 's#(\.git)?$##; s#.*github\.com[:/]##')"
echo "Release $TAG of $REPO at ${SHA:0:7}"; printf '%s\n' "$NOTES"
[ "${DRY_RUN:-}" = 1 ] && { echo "(dry run)"; exit 0; }
gh api -X POST "repos/$REPO/releases" -f tag_name="$TAG" -f target_commitish="$SHA" -f name="Study agent $V" -f body="$NOTES" --jq '.html_url'
