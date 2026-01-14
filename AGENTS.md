# PROJECT KNOWLEDGE BASE

**Generated:** 2026-01-14T15:23:25+08:00
**Commit:** ab6938f
**Branch:** master

## OVERVIEW
Minimal Docker-based AI coding environment (Debian 12) plus host-side build/run scripts.

## STRUCTURE
```
./
├── docker/
│   └── Dockerfile    # Container image definition (tools + user)
├── vibe              # CLI entrypoint: build/run
├── README.md         # Placeholder (currently empty)
└── AGENTS.md         # Agent instructions (this file)
```

## WHERE TO LOOK
| Task | Location | Notes |
|------|----------|-------|
| Add/remove installed tools | `docker/Dockerfile` | Prefer minimal layers; symlink into `~/.local/bin`.
| Change container user/UID/GID | `Dockerfile` + `vibe` | Build args via `UID`/`GID` env vars (defaults: 1000/100).
| Change APT mirror | `vibe` | Controlled via `APT_MIRROR` (default: empty; no override).
| Change which host files are mounted | `vibe` | `vibe run` mounts host auth/config files only if they exist (read-only).
| Change image/container names | `vibe` | Controlled via `IMAGE_NAME`, `CONTAINER_NAME`, `CONTAINER_USER`.

## CONVENTIONS (THIS REPO)
- Bash scripts use strict mode: `set -euo pipefail`.
- Container assumes a non-root user in `sudo` group.
- All user-installed CLIs are expected to be reachable via `~/.local/bin` in `PATH`.

## ANTI-PATTERNS (THIS PROJECT)
- Do not silently change mount behavior for host auth/config files (they are conditional and read-only by design).
- Avoid adding interactive prompts in scripts (fail fast with a clear error).
- Avoid changing `WORKDIR /project` unless you also update mounts and docs.

## SECURITY / REPRODUCIBILITY NOTES
- Dockerfile installs multiple tools via `curl | sh` / `curl | bash`. Treat this image as a dev sandbox, not a hardened runtime.
- `NOPASSWD` sudo is enabled for convenience.
- Tool versions are not pinned; rebuilds may change behavior.

## COMMANDS
```bash
# List available variants (Dockerfile.<name>)
./vibe list

# Build default image (docker/Dockerfile -> vibe-coding:latest)
./vibe build

# Build a variant (docker/Dockerfile.debian12 -> vibe-coding:debian12)
./vibe build debian12

# Run container (mounts current directory to /project)
./vibe run

# Run and build first
./vibe run --build

# Run and build a variant first
./vibe run debian12 --build

# Override names
IMAGE_NAME=vibe-coding:dev CONTAINER_NAME=vibe-coding-dev CONTAINER_USER=viber ./vibe run

# Override APT mirror (example: USTC mirror)
APT_MIRROR=http://mirrors.ustc.edu.cn/debian ./vibe build

# Override UID/GID (for mount ownership alignment)
UID=1000 GID=100 ./vibe build


```

## NOTES
- Current git state: `Dockerfile` and scripts may be untracked depending on local setup.
