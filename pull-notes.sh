#!/usr/bin/env bash
set -euo pipefail

# Pull the latest encrypted archive from GitHub and decrypt it.
# Usage: ./pull-notes.sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
NOTES_DIR="$SCRIPT_DIR/notesServer_enc_dec"
ARCHIVE="$SCRIPT_DIR/notesServer_enc"

# Load ENCRYPTION_PASSWORD from the `pass` password store when not already set.
# Store defaults to ~/.password-store-autre (NOTES_PASS_STORE), entry to
# "Security/motPassNotes" (NOTES_PASS_ENTRY).
# Falls back to the interactive prompt in the encrypt/decrypt scripts if unavailable.
load_password_from_pass() {
  [[ -n "${ENCRYPTION_PASSWORD:-}" ]] && return 0
  command -v pass >/dev/null 2>&1 || return 0
  local entry="${NOTES_PASS_ENTRY:-Security/motPassNotes}"
  local store="${NOTES_PASS_STORE:-$HOME/.password-store-autre}"
  if ENCRYPTION_PASSWORD="$(PASSWORD_STORE_DIR="$store" pass show "$entry" 2>/dev/null | head -n1)" && [[ -n "$ENCRYPTION_PASSWORD" ]]; then
    export ENCRYPTION_PASSWORD
    echo "Using password from pass entry: $entry"
  else
    unset ENCRYPTION_PASSWORD
    echo "Note: pass entry '$entry' not found in $store, falling back to prompt." >&2
  fi
}

cd "$SCRIPT_DIR"
git pull

load_password_from_pass

if [[ -d "$NOTES_DIR" ]]; then
  BACKUP_DIR="${NOTES_DIR}.bak.$(date +%Y%m%d%H%M%S)"
  echo "Note: $NOTES_DIR already exists, moving it to: $BACKUP_DIR"
  mv "$NOTES_DIR" "$BACKUP_DIR"
fi

"$SCRIPT_DIR/scripts/decrypt_folder.sh" "$ARCHIVE" "$SCRIPT_DIR"

echo "Notes decrypted into: $NOTES_DIR"
