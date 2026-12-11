#!/usr/bin/env bash
# provision-godot.sh — idempotent provisioning of the vendored Godot 4.8-stable
# editor binary (.godotengine/) and the gdmcp CLI (.tools/gdmcp/bin/).
# Spec: issue #8 (Brothertown-Language/mukunum-akisuwok-mayuk).
# Behavior: same-version artifact present and healthy -> no change;
# absent or mismatched -> restore via atomic (temp-dir extract + rename) move.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# --- Godot 4.8-stable editor binary -----------------------------------------
GODOT_VER="4.8-stable"
GODOT_BIN="Godot_v${GODOT_VER}_linux.x86_64"
GODOT_URL="https://github.com/godotengine/godot/releases/download/${GODOT_VER}/${GODOT_BIN}.zip"
GODOT_DIR="${REPO_ROOT}/.godotengine"
GODOT_EXE="${GODOT_DIR}/${GODOT_BIN}"

provision_godot() {
  if [ -f "$GODOT_EXE" ]; then
    if "$GODOT_EXE" --version 2>/dev/null | grep -qE '^4\.8\.stable(\.|$)'; then
      echo "godot: present at ${GODOT_VER} (${GODOT_EXE})"
      return 0
    fi
    echo "godot: present but not ${GODOT_VER} — restoring"
  fi
  echo "godot: downloading ${GODOT_URL}"
  curl -fL --retry 3 -o "${TMP}/${GODOT_BIN}.zip" "$GODOT_URL" || {
    echo "ERROR: download failed: ${GODOT_URL}" >&2
    echo "Manual step: download the zip, extract ${GODOT_BIN}, place it at ${GODOT_EXE}, chmod +x." >&2
    exit 1
  }
  local staging="${GODOT_DIR}.staging.$$"
  mkdir -p "$staging"
  unzip -o -q "${TMP}/${GODOT_BIN}.zip" -d "$staging/"
  mkdir -p "$GODOT_DIR"
  mv "$staging/${GODOT_BIN}" "${GODOT_DIR}/godot.tmp.$$"   # rename on-disk, then atomic move into place
  mv "${GODOT_DIR}/godot.tmp.$$" "$GODOT_EXE"
  rm -rf "$staging"
  chmod +x "$GODOT_EXE"
  echo "godot: provisioned (${GODOT_EXE})"
}

# --- gdmcp CLI (Godot MCP Native companion), pinned v1.0.8 -------------------
GDMCP_VER="1.0.8"
GDMCP_TARGET="x86_64-unknown-linux-gnu"
GDMCP_URL="https://github.com/yurineko73/Godot-MCP-Native/releases/download/v${GDMCP_VER}/gdmcp-${GDMCP_VER}-${GDMCP_TARGET}.zip"
GDMCP_BIN_DIR="${REPO_ROOT}/.tools/gdmcp/bin"
GDMCP_EXE="${GDMCP_BIN_DIR}/gdmcp"

gdmcp_version() {
  local v
  v="$("$1" --version 2>/dev/null | head -1)" || return 1
  [ "$v" = "gdmcp $GDMCP_VER" ]
}

provision_gdmcp() {
  if [ -f "$GDMCP_EXE" ]; then
    if gdmcp_version "$GDMCP_EXE"; then
      echo "gdmcp: present at ${GDMCP_VER} (${GDMCP_EXE})"
      return 0
    fi
    echo "gdmcp: present but not ${GDMCP_VER} — restoring"
  fi
  echo "gdmcp: downloading ${GDMCP_URL}"
  curl -fL --retry 3 -o "${TMP}/gdmcp.zip" "$GDMCP_URL" || {
    echo "ERROR: download failed: ${GDMCP_URL}" >&2
    echo "Manual step: upstream CLI Tools tab manual download, then place the binary at ${GDMCP_EXE}, chmod +x." >&2
    exit 1
  }
  local staging="${GDMCP_BIN_DIR}.staging.$$"
  mkdir -p "$staging"
  unzip -o -q "${TMP}/gdmcp.zip" -d "$staging/"
  mkdir -p "$GDMCP_BIN_DIR"
  mv "$(find "$staging" -type f -name gdmcp | head -1)" "${GDMCP_BIN_DIR}/gdmcp.tmp.$$"
  mv "${GDMCP_BIN_DIR}/gdmcp.tmp.$$" "$GDMCP_EXE"   # atomic move into place
  rm -rf "$staging"
  chmod +x "$GDMCP_EXE"
  echo "gdmcp: provisioned (${GDMCP_EXE})"
}

provision_godot
provision_gdmcp
