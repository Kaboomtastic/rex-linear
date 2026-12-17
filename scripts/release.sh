#!/bin/sh
# Release a new version: ./scripts/release.sh 1.2.0
#
# Sets VERSION in bin/tickets, commits and tags it, publishes a GitHub release
# (which is what `tickets` checks for), and points the Homebrew formula in the
# tap at the new release so that `brew upgrade rex-linear` installs it.
set -eu
version=${1:?usage: scripts/release.sh VERSION, such as 1.2.0}
repo=Kaboomtastic/rex-linear
tap=Kaboomtastic/homebrew-tap
cd "$(dirname "$0")/.."

case $version in v*) echo "Give the version without the v, such as 1.2.0" >&2; exit 1 ;; esac
[ "$(git branch --show-current)" = main ] || { echo "Release from main." >&2; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "Commit or stash your changes first." >&2; exit 1; }
git fetch -q origin main
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo "main isn't in step with origin/main." >&2; exit 1; }

sed -i '' "s/^VERSION = \".*\"/VERSION = \"$version\"/" bin/tickets
[ "$(bin/tickets --version)" = "tickets $version" ] || { echo "Couldn't set the version." >&2; exit 1; }
if ! git diff --quiet; then
  git commit -q -am "Release $version"
fi
git tag -a "v$version" -m "Release $version"
git push -q origin main "v$version"
gh release create "v$version" --repo "$repo" --title "$version" --generate-notes

url="https://github.com/$repo/archive/refs/tags/v$version.tar.gz"
sha=$(curl -fsSL "$url" | shasum -a 256 | cut -d' ' -f1)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
gh repo clone "$tap" "$work/tap" -- -q
formula="$work/tap/Formula/rex-linear.rb"
sed -i '' -e "s|^  url \".*\"|  url \"$url\"|" -e "s|^  sha256 \".*\"|  sha256 \"$sha\"|" "$formula"
git -C "$work/tap" commit -q -am "rex-linear $version"
git -C "$work/tap" push -q
echo "Released $version. Homebrew users get it with: brew upgrade rex-linear"
