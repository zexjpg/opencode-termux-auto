#!/data/data/com.termux/files/usr/bin/bash
# Install OpenCode (V1 or V2) for Termux from zexjpg/opencode-termux-auto
#
# Usage:
#   install-opencode-select.sh              -> newest V2 (default, recommended)
#   install-opencode-select.sh v2           -> newest V2
#   install-opencode-select.sh v1           -> newest V1 (legacy line)
#   install-opencode-select.sh 2.4.2        -> specific V2 version
#   install-opencode-select.sh 1.19.6       -> specific V1 version
#
# Piped installs (curl | bash) are non-interactive and default to V2.
# Running the script directly in a terminal shows a picker.

REPO="zexjpg/opencode-termux-auto"
TMP="${TMPDIR:-$PREFIX/tmp}"
MIRROR="https://gh-proxy.com"

G='\033[1;32m'; R='\033[1;31m'; Y='\033[1;33m'; N='\033[0m'
log() { printf "${G}[install]${N} %s\n" "$*"; }
warn() { printf "${Y}[install]${N} %s\n" "$*"; }
die() { printf "${R}[install]${N} %s\n" "$*" >&2; exit 1; }

command -v dpkg >/dev/null 2>&1 || die "dpkg required (are you on Termux?)"
command -v curl >/dev/null 2>&1 || die "curl required (apt install curl)"

# api_latest <tag-prefix> : newest release tag starting with v1. / v2.
api_latest() {
  local pat="$1" out
  out=$(curl -sL --connect-timeout 10 \
    "$MIRROR/https://api.github.com/repos/$REPO/releases?per_page=30" 2>/dev/null \
    | grep -oE "\"tag_name\": *\"${pat}\.[0-9.]+\"" | head -1 \
    | grep -oE "${pat}\.[0-9.]+" | sed 's/^v//')
  if [ -z "$out" ]; then
    out=$(curl -sL --connect-timeout 10 \
      "https://api.github.com/repos/$REPO/releases?per_page=30" 2>/dev/null \
      | grep -oE "\"tag_name\": *\"${pat}\.[0-9.]+\"" | head -1 \
      | grep -oE "${pat}\.[0-9.]+" | sed 's/^v//')
  fi
  printf '%s' "$out"
}

CHOICE="${1:-}"

# Interactive picker when run directly in a terminal
if [ -z "$CHOICE" ] && [ -t 0 ]; then
  V2V=$(api_latest "v2")
  V1V=$(api_latest "v1")
  echo "Available OpenCode builds:"
  echo "  1) OpenCode V2  v${V2V:-unavailable}   (recommended - active line, newest features)"
  echo "  2) OpenCode V1  v${V1V:-unavailable}   (legacy - maintenance line, frozen upstream)"
  printf "Select [1/2, default 1]: "
  ANS=""
  read -r ANS < /dev/tty 2>/dev/null || ANS=""
  case "$ANS" in 2) CHOICE="v1";; *) CHOICE="v2";; esac
elif [ -z "$CHOICE" ]; then
  CHOICE="v2"
fi

case "$CHOICE" in
  v2|2)   GEN=2; VERSION=$(api_latest "v2") ;;
  v1|1)   GEN=1; VERSION=$(api_latest "v1") ;;
  2.*)    GEN=2; VERSION="${CHOICE#v}" ;;
  1.*)    GEN=1; VERSION="${CHOICE#v}" ;;
  *) die "Unknown selection '$CHOICE'. Use: v1 | v2 | <version> (e.g. 2.4.2)" ;;
esac

[ -n "$VERSION" ] || die "No release found for '$CHOICE'. Try a specific version, e.g. install-opencode-select.sh 2.4.2"

if [ "$GEN" = "2" ]; then
  DEB="opencode-v2_${VERSION}_aarch64.deb"
  CMD="opencode-v2"
else
  DEB="opencode_${VERSION}_aarch64.deb"
  CMD="opencode"
fi

log "Installing OpenCode V$GEN v$VERSION ($CMD)"

log "Installing dependencies..."
apt install -y glibc-repo >/dev/null 2>&1
apt update >/dev/null 2>&1 || true
apt install -y glibc openssl-glibc >/dev/null 2>&1 || true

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

log "Done! Run: $CMD --version"
if [ "$GEN" = "2" ]; then
  warn "Note: V1 ('opencode') and V2 ('opencode-v2') can be installed side by side."
fi
