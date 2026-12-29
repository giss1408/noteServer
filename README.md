# Note Server

Notes live in `notesServer_enc_dec/` (plaintext, never committed — see
`.gitignore`). Only the encrypted archive (`notesServer_enc` +
`notesServer_enc.sha256`) is tracked in this git repo.

## Prerequisites
`openssl`, `tar`, `sha256sum` (optional).

## Usage

```bash
# Encrypt notesServer_enc_dec/ and push the archive to GitHub
./push-notes.sh

# Pull the latest archive from GitHub and decrypt it
./pull-notes.sh
```

Both scripts read the encryption password from the [`pass`](https://www.passwordstore.org/)
entry `Security/motPassNotes` in the store `~/.password-store-autre` (override with
`NOTES_PASS_ENTRY` / `NOTES_PASS_STORE`). If `pass` or the entry is unavailable they prompt
interactively; `ENCRYPTION_PASSWORD` in the environment takes precedence.

Files/folders inside `notesServer_enc_dec/.encryptignore` are excluded from
the encrypted archive (e.g. `site/`, `mkdocs-env/`, `__pycache__/`).

To view/edit the notes locally (docs site, docker-compose), see
`notesServer_enc_dec/start-scripts/README.md`.
