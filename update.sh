#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$(readlink -f "$BASH_SOURCE")")"

versions=( "$@" )
if [ ${#versions[@]} -eq 0 ]; then
	versions=( 6 )
fi

allVersions="$(
	git ls-remote --tags https://github.com/vrana/adminer.git \
		| cut -d$'\t' -f2 \
		| grep -E '^refs/tags/v[0-9]+\.[0-9]+' \
		| cut -dv -f2 \
		| sort -rV
)"

for version in "${versions[@]}"; do
	fullVersion="$(
		grep -E "^${version}([.-]|$)" <<<"$allVersions" \
			| head -1
	)"
	if [ -z "$fullVersion" ]; then
		echo >&2 "error: cannot determine full version for '$version'"
		exit 1
	fi

	echo "$version: $fullVersion"

	downloadSha256="$(
		curl -fsSL "https://github.com/vrana/adminer/releases/download/v${fullVersion}/adminer-${fullVersion}.php" \
			| sha256sum \
			| cut -d' ' -f1
	)"
	echo "  - adminer-${fullVersion}.php: $downloadSha256"

	srcDownloadSha256="$(
		curl -fsSL "https://github.com/vrana/adminer/archive/v${fullVersion}.tar.gz" \
			| sha256sum \
			| cut -d' ' -f1
	)"
	echo "  - v${fullVersion}.tar.gz: $srcDownloadSha256"

	dockerfile="$version/Dockerfile"
	tempDockerfile="$(mktemp "${dockerfile}.XXXXXX")"
	trap 'rm -f "$tempDockerfile"' EXIT
	cp -p "$dockerfile" "$tempDockerfile"
	sed -E \
		-e 's/^(ENV[[:space:]]+ADMINER_VERSION=).*/\1'"$fullVersion"'/' \
		-e 's/^(ENV[[:space:]]+ADMINER_DOWNLOAD_SHA256=).*/\1'"$downloadSha256"'/' \
		-e 's/^(ENV[[:space:]]+ADMINER_SRC_DOWNLOAD_SHA256=).*/\1'"$srcDownloadSha256"'/' \
		"$dockerfile" > "$tempDockerfile"
	mv "$tempDockerfile" "$dockerfile"
	trap - EXIT
done
