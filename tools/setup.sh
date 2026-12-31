#!/usr/bin/env bash
# Gets a Linux machine ready to work on Pirate Skies. Safe to run again.
#   tools/setup.sh             Godot, enough for every test
#   tools/setup.sh pictures    also what tools/shot.sh needs to take pictures
set -euo pipefail

VERSION="4.8-stable"
NAME="Godot_v${VERSION}_linux.x86_64"
BASE="${GODOT_BASE_URL:-https://github.com/godotengine/godot/releases/download}/${VERSION}"

as_root() {
  if [ "$(id -u)" -eq 0 ]; then "$@"
  elif command -v sudo >/dev/null 2>&1; then sudo "$@"
  else echo "This step needs root or sudo: $*" >&2; return 1
  fi
}

ready() { command -v godot >/dev/null 2>&1 && godot --headless --version 2>/dev/null | grep -q "^${VERSION/-/.}\."; }

unpack() { # archive, folder. Uses whichever tool this machine has.
  if command -v unzip >/dev/null 2>&1; then unzip -oq "$1" -d "$2"
  elif command -v python3 >/dev/null 2>&1; then python3 -m zipfile -e "$1" "$2"
  elif command -v bsdtar >/dev/null 2>&1; then bsdtar -xf "$1" -C "$2"
  elif command -v node >/dev/null 2>&1; then node "$(dirname "$0")/unzip.mjs" "$1" "$2"
  else echo "Nothing here can open a zip file: no unzip, python3, bsdtar or node." >&2; return 1
  fi
}

if ready; then
  echo "Godot ${VERSION} is already installed."
else
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  echo "Downloading Godot ${VERSION}..."
  curl -fsSL --retry 3 -o "$tmp/godot.zip" "$BASE/$NAME.zip"
  curl -fsSL --retry 3 -o "$tmp/sums.txt" "$BASE/SHA512-SUMS.txt"
  want="$(awk -v f="$NAME.zip" '{n = $2; sub(/^\*/, "", n)} n == f {print $1}' "$tmp/sums.txt")"
  have="$(sha512sum "$tmp/godot.zip" | cut -d' ' -f1)"
  if [ -z "$want" ] || [ "$want" != "$have" ]; then
    echo "The Godot download doesn't match its published checksum. Stopping." >&2
    exit 1
  fi
  unpack "$tmp/godot.zip" "$tmp"
  as_root install -m 0755 "$tmp/$NAME" /usr/local/bin/godot
  echo "Installed Godot $(godot --headless --version)"
fi

if [ "${1:-}" = pictures ]; then
  if command -v xvfb-run >/dev/null 2>&1 && compgen -G "/usr/share/glvnd/egl_vendor.d/*mesa*.json" >/dev/null; then
    echo "The picture tools are already installed."
  elif as_root apt-get update -qq && as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
      xvfb xauth libgl1 libgl1-mesa-dri libglx-mesa0 libegl1 libegl-mesa0 libfontconfig1 libxkbcommon0 \
      libx11-6 libxcursor1 libxext6 libxi6 libxinerama1 libxrandr2 libxrender1 >/dev/null; then
    echo "Installed the picture tools."
  else
    echo "Note: the picture tools didn't install. Tests still work, but tools/shot.sh won't."
  fi
fi
