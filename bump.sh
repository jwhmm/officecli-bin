#!/usr/bin/env bash
# Bump PKGBUILD to the latest (or a given) upstream release and refresh .SRCINFO.
# Usage: ./bump.sh [version]        version may be "1.2.3" or "v1.2.3"
# Exits 0 without touching files when already at that version.

set -euo pipefail
cd "$(dirname "$0")"

REPO=iOfficeAI/OfficeCLI
current=$(awk -F= '/^pkgver=/{print $2; exit}' PKGBUILD)

if [[ -n "${1:-}" ]]; then
  version=${1#v}
else
  api="https://api.github.com/repos/${REPO}/releases/latest"
  if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    version=$(curl -fsSL -H "Authorization: Bearer ${GITHUB_TOKEN}" "$api" | jq -r '.tag_name // empty')
  else
    # Unauthenticated API is rate limited; the HTML redirect is the fallback.
    version=$(curl -fsSL "$api" 2>/dev/null | jq -r '.tag_name // empty' 2>/dev/null || true)
    if [[ -z $version ]]; then
      version=$(curl -fsSL -o /dev/null -w '%{url_effective}' \
        "https://github.com/${REPO}/releases/latest" | sed 's#.*/tag/##')
    fi
  fi
  version=${version#v}
fi

if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "error: unexpected version tag '${version}'" >&2
  exit 1
fi

if [[ $version == "$current" ]]; then
  echo "already at ${current}, nothing to do"
  exit 0
fi

base="https://github.com/${REPO}/releases/download/v${version}"
sums=$(curl -fsSL "${base}/SHA256SUMS")
x64=$(awk '$2 == "officecli-linux-x64" { print $1; exit }' <<<"$sums")
arm64=$(awk '$2 == "officecli-linux-arm64" { print $1; exit }' <<<"$sums")
if [[ -z $x64 || -z $arm64 ]]; then
  echo "error: v${version} SHA256SUMS lacks linux-x64/linux-arm64" >&2
  exit 1
fi
lic=$(curl -fsSL "https://raw.githubusercontent.com/${REPO}/v${version}/LICENSE" | sha256sum | cut -d' ' -f1)

sed -i -E "s|^pkgver=.*|pkgver=${version}|" PKGBUILD
sed -i -E "s|^sha256sums=\('[^']*'\)|sha256sums=('${lic}')|" PKGBUILD
sed -i -E "s|^sha256sums_x86_64=\('[^']*'\)|sha256sums_x86_64=('${x64}')|" PKGBUILD
sed -i -E "s|^sha256sums_aarch64=\('[^']*'\)|sha256sums_aarch64=('${arm64}')|" PKGBUILD

makepkg --printsrcinfo > .SRCINFO
echo "bumped ${current} -> ${version}"
