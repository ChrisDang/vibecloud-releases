#!/bin/sh
set -e

REPO="ChrisDang/vibecloud-releases"
INSTALL_DIR="/usr/local/bin"
BINARY="vibecloud"

# --- Detect OS -----------------------------------------------------------------
OS="$(uname -s)"
case "$OS" in
  Darwin)  OS="darwin" ;;
  Linux)   OS="linux" ;;
  *)       echo "Unsupported OS: $OS"; exit 1 ;;
esac

# --- Detect architecture -------------------------------------------------------
ARCH="$(uname -m)"
case "$ARCH" in
  x86_64|amd64)  ARCH="amd64" ;;
  arm64|aarch64) ARCH="arm64" ;;
  *)             echo "Unsupported architecture: $ARCH"; exit 1 ;;
esac

# --- Resolve version -----------------------------------------------------------
if [ -n "$VIBECLOUD_VERSION" ]; then
  VERSION="$VIBECLOUD_VERSION"
else
  VERSION="$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" \
    | grep '"tag_name"' | head -1 | cut -d'"' -f4)"
fi

if [ -z "$VERSION" ]; then
  echo "Error: could not determine latest version."
  exit 1
fi

# Strip leading "v" for the archive filename
VERSION_NUM="${VERSION#v}"

# --- Download and install ------------------------------------------------------
ARCHIVE="vibecloud_${OS}_${ARCH}.tar.gz"
URL="https://github.com/${REPO}/releases/download/${VERSION}/${ARCHIVE}"

echo "Downloading vibecloud ${VERSION} for ${OS}/${ARCH}..."

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

curl -fsSL "$URL" -o "${TMPDIR}/${ARCHIVE}"
tar -xzf "${TMPDIR}/${ARCHIVE}" -C "$TMPDIR"

# Install — try without sudo first, fall back to sudo
if [ -w "$INSTALL_DIR" ]; then
  mv "${TMPDIR}/${BINARY}" "${INSTALL_DIR}/${BINARY}"
else
  echo "Need sudo to install to ${INSTALL_DIR}"
  sudo mv "${TMPDIR}/${BINARY}" "${INSTALL_DIR}/${BINARY}"
fi

chmod +x "${INSTALL_DIR}/${BINARY}"

echo "vibecloud ${VERSION} installed to ${INSTALL_DIR}/${BINARY}"
