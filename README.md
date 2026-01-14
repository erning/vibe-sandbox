# vibe-docker

## Overview
This repo is a Docker-based sandbox for “vibe coding”: a Debian 12 dev container with common CLI tooling (and AI coding tools) plus a small launcher script (`./vibe`) to build/run it.

- `./vibe build <name>` builds from `docker/Dockerfile.<name>` and tags `vibe-coding:<name>` by default.
- `./vibe build` (no name) builds from `docker/Dockerfile` and tags `vibe-coding:latest` by default.
- `./vibe run` runs the image and mounts your current directory to `/project`.

## Requirements
- Docker installed and running (Docker Desktop or equivalent).
- Internet access on first build (the image installs multiple tools via `curl | sh`).

## Quickstart
```bash
# List available variants (Dockerfile.<name>)
./vibe list
```


```bash
# Build the default image (docker/Dockerfile -> vibe-coding:latest)
./vibe build

# Build a variant (docker/Dockerfile.debian12 -> vibe-coding:debian12)
./vibe build debian12

# Run container (mounts current directory to /project)
./vibe run

# Or run and build first
./vibe run --build

# Run and build a variant first
./vibe run debian12 --build
```

Inside the container:
```bash
cd /project

# Example: run the coding tool with relaxed permissions
claude --allow-dangerously-skip-permissions
```

## Commands
### `./vibe build [name]`
Builds the Docker image.

- Dockerfile path:
  - default: `docker/Dockerfile`
  - with `name`: `docker/Dockerfile.<name>`
- Default image tag (when `IMAGE_NAME` is not set):
  - default: `vibe-coding:latest`
  - with `name`: `vibe-coding:<name>`
- Build context: the directory containing `./vibe`.
- Build args: `UID`, `GID`, `USER`, and optional `APT_MIRROR`.

### `./vibe run [--build]`
Runs the container.

- Mounts `$(pwd)` to `/project` (read/write).
- Optionally mounts select host files under `$HOME` only if they exist (read-only).
- `--build` (or `VIBE_BUILD_ON_RUN=1`) will run `./vibe build` first.

## Environment Variables
These affect `./vibe` at runtime:

- `IMAGE_NAME`: image tag override (default depends on `name`: `vibe-coding:<name>` or `vibe-coding:latest`).
- `CONTAINER_NAME`: container name (default: `vibe-coding`).
- `CONTAINER_USER`: username inside container (default: `viber`).
- `UID`: build arg for container user id (default: `1000`).
- `GID`: build arg for container group id (default: `100`).
- `APT_MIRROR`: if set (non-empty), temporarily overrides Debian apt mirror during `apt-get install` only.
- `VIBE_BUILD_ON_RUN`: set to `1` to auto-build on `./vibe run`.

Examples:
```bash
# Use USTC Debian mirror for faster downloads
APT_MIRROR=http://mirrors.ustc.edu.cn/debian ./vibe build

# Match container UID/GID to your host user for mounted files
UID=1000 GID=100 ./vibe build

# Custom image/container names
IMAGE_NAME=vibe-coding:dev CONTAINER_NAME=vibe-coding-dev ./vibe run
```

## Mounts
### Project mount
- Host: current directory (`$(pwd)`)
- Container: `/project`
- Mode: read/write

### Optional host HOME mounts (read-only)
If the host path exists, it is mounted read-only into the container at the corresponding path under `/home/$CONTAINER_USER/...`.

Currently attempted (HOME-relative paths):
- `.config/opencode/opencode.json`
- `.local/share/opencode/auth.json`
- `.config/cce`
- `.factory/config.json`
- `.factory/auth.json`
- `.gitconfig`
- `.gitignore_global`
- `.config/git/config`
- `.config/git/ignore`

## Security Notes
- This is a dev sandbox, not a hardened runtime image.
- The Dockerfile installs multiple tools using remote scripts (`curl | sh` / `curl | bash`). Rebuilds can change tool versions.
- The container enables passwordless sudo for convenience.
- `APT_MIRROR` is applied only during apt install steps; the original `/etc/apt/sources.list.d/debian.sources` is restored afterward.

## Troubleshooting
- “docker daemon is not available”: start Docker Desktop (or your Docker service) and retry.
- “permission denied” / files owned by root in your project directory:
  - rebuild with matching `UID`/`GID` so the container user aligns with your host user.
- Optional mounts not appearing:
  - `./vibe run` only mounts host files under `$HOME` if they exist.
  - Mounts are read-only by design.
