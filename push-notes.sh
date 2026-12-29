#!/usr/bin/env bash
set -euo pipefail

# Encrypt the notes folder and push the encrypted archive to GitHub.
# Usage: ./push-notes.sh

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

[[ -d "$NOTES_DIR" ]] || { echo "Error: notes folder not found: $NOTES_DIR" >&2; exit 1; }

cd "$SCRIPT_DIR"
git pull --ff-only

load_password_from_pass

"$SCRIPT_DIR/scripts/encrypt_folder.sh" "$NOTES_DIR" "$ARCHIVE"

git add notesServer_enc notesServer_enc.sha256

if git diff --cached --quiet; then
  echo "No changes to push."
  exit 0
fi

git commit -m "Update encrypted notes"
git push

echo "Notes encrypted and pushed to GitHub."
