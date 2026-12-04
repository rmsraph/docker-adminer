# AGENTS.md

## Project
Docker image packaging Adminer 6 as a single-file PHP app on Chainguard PHP 8.6. The only deliverable is `6/Dockerfile`; no application source is vendored—Adminer is downloaded at build time from GitHub releases.

## Build & run
- Build context is `./6`, not repo root: `docker build -t adminer:6 ./6` (or `podman build ...`). There is no `docker` CLI locally; use `podman`.
- Run: `docker run --rm -p 8080:8080 adminer:6`. Image listens on 8080; final stage runs as UID 65532 (`php` user).

## Version bump
- `./update.sh [6]` (defaults to 6) queries `vrana/adminer` tags, computes SHA-256 of the Adminer PHP file and source tarball, and rewrites the `ENV` lines in `6/Dockerfile`. Requires network plus `curl`, `git`, `sha256sum`.
- Edits `6/Dockerfile` in place; review the diff before committing. Uses a temp file + `mv` (not `sed -i`) for macOS/BSD sed compatibility—keep it that way.
- CI extracts the version with `awk '$1 == "ENV" && $2 ~ /^ADMINER_VERSION=/' 6/Dockerfile`; keep the whitespace-separated `ENV ADMINER_VERSION=x.y.z` form.

## CI / verification
- `.github/workflows/image.yml`: builds `./6`, then smoke-tests PHP modules present (`mysqli PDO pdo_mysql pdo_odbc pdo_dblib pdo_pgsql pdo_sqlite`), HTTP 200 after a container restart, version string `<span class='version'>X.Y.Z`, and no `<b>Warning</b>:`. Reproduce locally with podman.
- Publishing (multi-arch `linux/amd64,linux/arm64`; tags patch/`6`/`latest` plus `-standalone`) only on push to `main`/`master` or `v*` tags; needs `DOCKERHUB_USERNAME`/`DOCKERHUB_TOKEN` secrets.

## Architecture notes
- Build stage (`cgr.dev/chainguard/php:8.6-dev`, root) installs PHP extensions and runs `lddtree --copy-to-tree /runtime-deps /usr/lib/php/modules/*.so` to collect shared-lib deps; final stage (`cgr.dev/chainguard/php:8.6`) copies `/runtime-deps/`, PHP conf, and `/app/`. Do not add runtime packages to the final stage.
- PHP limits live in `/etc/php/conf.d/0-upload_large_dumps.ini` (upload/post 128M, memory 1G, exec 600s, input vars 5000). Edit there, not via env.
- `docker-readme.md` is the Docker Hub description (separate from `README.md`); update manually when publishing-relevant details change. It hardcodes version examples.

## Gotchas
- No test/lint/typecheck targets in repo; verification is `podman build` + smoke run.
- Default branch is `master` (not `main`); CI triggers on both.
- `update.sh` defaults to version `6` when no args.
- Port 8080 may be occupied locally by another container; map a different host port for smoke tests.
