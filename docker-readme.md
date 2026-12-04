# Adminer on Chainguard PHP

[![Docker Pulls](https://img.shields.io/docker/pulls/rmsraph/adminer)](https://hub.docker.com/r/rmsraph/adminer)
[![Docker Version](https://img.shields.io/docker/v/rmsraph/adminer?sort=semver)](https://hub.docker.com/r/rmsraph/adminer/tags)
[![Build](https://github.com/rmsraph/docker-adminer/actions/workflows/image.yml/badge.svg)](https://github.com/rmsraph/docker-adminer/actions/workflows/image.yml)
[![Architectures](https://img.shields.io/badge/arch-amd64%20%7C%20arm64-blue)](https://hub.docker.com/r/rmsraph/adminer)

A standalone Adminer 6 image built on Chainguard PHP. It runs the standard, single-file Adminer application as an unprivileged user and supports both `linux/amd64` and `linux/arm64`.

This is a community-maintained image derived from [TimWolla/docker-adminer](https://github.com/TimWolla/docker-adminer). It is **not** the Docker Official Image and is not maintained by the Adminer or upstream Docker image maintainers.

## Quick start

```sh
docker run -d \
  --name adminer \
  --restart unless-stopped \
  -p 8080:8080 \
  rmsraph/adminer:6
```

Open [http://localhost:8080](http://localhost:8080). Enter your database server, username, and password in the Adminer login form.

To stop and remove the container:

```sh
docker rm -f adminer
```

## Available tags

The following tags point to the same multi-platform image manifest:

- `rmsraph/adminer:6.3.2` — pinned Adminer release
- `rmsraph/adminer:6` — latest Adminer 6 release
- `rmsraph/adminer:latest` — latest Adminer 6 release
- `rmsraph/adminer:6.3.2-standalone`
- `rmsraph/adminer:6-standalone`
- `rmsraph/adminer:standalone`

The patch-version tags are updated when the Adminer version in this image changes. Use a pinned version tag when you want to control upgrades.

## Supported architectures

- `linux/amd64`
- `linux/arm64`

Docker automatically selects the matching image for your host architecture.

## Database support

The image includes PHP drivers for:

- MySQL and MariaDB (`mysqli`, PDO MySQL)
- PostgreSQL (PDO PostgreSQL)
- SQLite (PDO SQLite)
- ODBC (PDO ODBC)
- Microsoft SQL Server and Sybase through FreeTDS (PDO DBLIB)

The database servers are not included in this image. They must be reachable from the container over your network. In the Adminer login form, use a hostname or IP address that the container can reach.

## Configuration

The web interface listens on container port `8080`. Map this port to a host port with `-p HOST_PORT:8080`.

This image uses the standard Adminer release without fork-specific startup configuration. Variables and features such as `ADMINER_DEFAULT_SERVER`, `ADMINER_DESIGN`, and `ADMINER_PLUGINS` are not provided.

PHP limits are configured for database administration and imports:

- Upload size: `128M`
- POST size: `128M`
- Memory limit: `1G`
- Maximum execution time: `600` seconds
- Maximum input variables: `5000`

## Security notes

Adminer provides direct access to your databases. Do not expose it to the public internet without additional protection. Restrict access using a private network, firewall, VPN, or an authenticated reverse proxy with TLS, and use database accounts with only the permissions they need.

The image runs PHP's built-in web server. It is intended for trusted or internal use and is not a PHP-FPM image or a high-concurrency web-server setup.

The final image uses the non-development Chainguard PHP runtime and runs as an unprivileged user. Build tools are used only in the build stage.

## Source and attribution

- Image source: [github.com/rmsraph/docker-adminer](https://github.com/rmsraph/docker-adminer)
- Derived from: [github.com/TimWolla/docker-adminer](https://github.com/TimWolla/docker-adminer)
- Adminer: [adminer.org](https://www.adminer.org/)

Adminer is distributed under Apache License 2.0 or GPL 2.0. Review the licenses of Adminer and the other components when redistributing this image.
