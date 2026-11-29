#!/data/data/com.termux/files/usr/bin/bash
# Install OpenCode V2 for Termux from zexjpg/opencode-termux-auto
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/zexjpg/opencode-termux-auto/main/install-opencode-v2.sh | bash
#   ... or pin a version:  install-opencode-v2.sh 2.4.2

REPO="zexjpg/opencode-termux-auto"
VERSION="${1:-latest}"
TMP="${TMPDIR:-$PREFIX/tmp}"
MIRROR="https://gh-proxy.com"

G='\033[1;32m'; R='\033[1;31m'; N='\033[0m'
log() { printf "${G}[install-v2]${N} %s\n" "$*"; }
die() { printf "${R}[install-v2]${N} %s\n" "$*" >&2; exit 1; }

command -v dpkg >/dev/null 2>&1 || die "dpkg required (are you on Termux?)"
command -v curl >/dev/null 2>&1 || die "curl required (apt install curl)"

if [ "$VERSION" = "latest" ]; then
  log "Detecting latest V2 version..."
  # Pick the newest release whose tag starts with v2. (V1 tags start with v1.)
  # NOTE: GitHub REST API returns pretty JSON with a space after the colon,
  # so the pattern must allow optional whitespace: "tag_name": "v2.x.y"
  VERSION=$(curl -sL --connect-timeout 10 \
    "$MIRROR/https://api.github.com/repos/$REPO/releases?per_page=30" 2>/dev/null \
    | grep -oE '"tag_name": *"v2\.[0-9.]+"' | head -1 | grep -oE 'v2\.[0-9.]+' | sed 's/^v//')
  if [ -z "$VERSION" ]; then
    VERSION=$(curl -sL --connect-timeout 10 \
      "https://api.github.com/repos/$REPO/releases?per_page=30" 2>/dev/null \
      | grep -oE '"tag_name": *"v2\.[0-9.]+"' | head -1 | grep -oE 'v2\.[0-9.]+' | sed 's/^v//')
  fi
  [ -n "$VERSION" ] || die "No V2 release found. Specify version: install-opencode-v2.sh 2.4.2"
  log "Latest V2: $VERSION"
fi

log "Installing dependencies..."
apt install -y glibc-repo >/dev/null 2>&1
apt update >/dev/null 2>&1 || true
apt install -y glibc openssl-glibc >/dev/null 2>&1 || true

DEB="opencode-v2_${VERSION}_aarch64.deb"
URL="https://github.com/$REPO/releases/download/v$VERSION/$DEB"
MURL="$MIRROR/$URL"

log "Downloading $DEB (via mirror)..."
curl -fL -o "$TMP/$DEB" "$MURL" --connect-timeout 15 --speed-time 30 --speed-limit 1024 || {
  log "Mirror slow, trying direct..."
  curl -fL -o "$TMP/$DEB" "$URL" --connect-timeout 10 --retry 2 || die "Download failed."
}

log "Installing..."
dpkg -i "$TMP/$DEB" || { apt install -f -y && dpkg -i "$TMP/$DEB"; }
rm -f "$TMP/$DEB"

log "Done! Run: opencode-v2 --version"
