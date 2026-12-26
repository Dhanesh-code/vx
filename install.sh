#!/bin/sh
# Copyright (c) 2026 Dhanesh Singh. All Rights Reserved.
# User-level macOS / Linux installer for vx (no root required).
set -eu

REPO="${VX_REPO:-Dhanesh-code/vx}"
VERSION="${VX_VERSION:-latest}"
INSTALL_DIR="${VX_INSTALL_DIR:-$HOME/.local/bin}"

OS="$(uname -s)"
ARCH="$(uname -m)"
case "$OS" in
    Darwin) os_tag="macos" ;;
    Linux)  os_tag="linux" ;;
    *) echo "Unsupported OS: $OS" >&2; exit 1 ;;
esac
case "$ARCH" in
    arm64|aarch64) arch_tag="arm64" ;;
    x86_64|amd64)  arch_tag="x86_64" ;;
    *) echo "Unsupported arch: $ARCH" >&2; exit 1 ;;
esac

ASSET="vx-${os_tag}-${arch_tag}.tar.gz"
if [ "$VERSION" = "latest" ]; then
    BASE="https://github.com/${REPO}/releases/latest/download"
else
    BASE="https://github.com/${REPO}/releases/download/${VERSION}"
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading ${ASSET}..."
curl -fsSL "${BASE}/${ASSET}" -o "${TMP}/${ASSET}"
curl -fsSL "${BASE}/SHA256SUMS.txt" -o "${TMP}/SHA256SUMS.txt"

EXPECTED="$(grep " ${ASSET}\$" "${TMP}/SHA256SUMS.txt" | awk '{print $1}' | head -n 1)"
if [ -z "$EXPECTED" ]; then
    echo "Checksum entry missing for ${ASSET}" >&2
    exit 1
fi
if command -v sha256sum >/dev/null 2>&1; then
    ACTUAL="$(sha256sum "${TMP}/${ASSET}" | awk '{print $1}')"
else
    ACTUAL="$(shasum -a 256 "${TMP}/${ASSET}" | awk '{print $1}')"
fi
if [ "$ACTUAL" != "$EXPECTED" ]; then
    echo "SHA-256 mismatch! expected=${EXPECTED} actual=${ACTUAL}" >&2
    exit 1
fi
echo "SHA-256 verified OK."

mkdir -p "$INSTALL_DIR"
tar -xzf "${TMP}/${ASSET}" -C "$INSTALL_DIR"
chmod +x "${INSTALL_DIR}/vx" "${INSTALL_DIR}/vortex-agentd"
echo "Installed vx + vortex-agentd to ${INSTALL_DIR}"
case ":${PATH}:" in
    *":${INSTALL_DIR}:"*) ;;
    *) echo "Add ${INSTALL_DIR} to PATH (or run: ${INSTALL_DIR}/vx install-path)" ;;
esac
