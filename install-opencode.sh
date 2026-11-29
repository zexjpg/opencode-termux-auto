#!/data/data/com.termux/files/usr/bin/bash
# Install OpenCode V1 for Termux from zexjpg/opencode-termux-auto

REPO="zexjpg/opencode-termux-auto"
VERSION="${1:-latest}"
TMP="${TMPDIR:-$PREFIX/tmp}"
MIRROR="https://gh-proxy.com"

G='\033[1;32m'; R='\033[1;31m'; N='\033[0m'
log() { printf "${G}[install]${N} %s\n" "$*"; }
die() { printf "${R}[install]${N} %s\n" "$*" >&2; exit 1; }

command -v dpkg >/dev/null 2>&1 || die "dpkg required (are you on Termux?)"
command -v curl >/dev/null 2>&1 || die "curl required (apt install curl)"

if [ "$VERSION" = "latest" ]; then
  log "Detecting latest V1 version..."
  # Fast path: releases/latest redirect - only valid while it points to a v1.x tag
  VERSION=$(curl -sL --connect-timeout 5 -o /dev/null -w '%{url_effective}' \
    "https://github.com/$REPO/releases/latest" 2>/dev/null | grep -o 'tag/v[0-9.]*' | grep -o '[0-9].*')
  case "$VERSION" in
    1.*) ;;
    *) VERSION="" ;;
  esac
  # Fallback: newest release tag starting with v1. (GitHub API returns pretty
  # JSON with a space after the colon, so allow optional whitespace.)
  if [ -z "$VERSION" ]; then
    VERSION=$(curl -sL --connect-timeout 10 \
      "$MIRROR/https://api.github.com/repos/$REPO/releases?per_page=30" 2>/dev/null \
      | grep -oE '"tag_name": *"v1\.[0-9.]+"' | head -1 | grep -oE 'v1\.[0-9.]+' | sed 's/^v//')
  fi
  if [ -z "$VERSION" ]; then
    VERSION=$(curl -sL --connect-timeout 10 \
      "https://api.github.com/repos/$REPO/releases?per_page=30" 2>/dev/null \
      | grep -oE '"tag_name": *"v1\.[0-9.]+"' | head -1 | grep -oE 'v1\.[0-9.]+' | sed 's/^v//')
  fi
  VERSION="${VERSION#v}"
  [ -n "$VERSION" ] || die "Failed. Specify version: install-opencode.sh 1.19.6"
  log "Latest V1: $VERSION"
fi

log "Installing dependencies..."
apt install -y glibc-repo >/dev/null 2>&1
apt update >/dev/null 2>&1 || true
apt install -y glibc openssl-glibc >/dev/null 2>&1 || true

DEB="opencode_${VERSION}_aarch64.deb"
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

log "Done! Run: opencode --version"
