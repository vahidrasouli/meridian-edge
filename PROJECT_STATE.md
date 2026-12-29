# Project State

## Overview & Stack
- **Repo:** `vahidrasouli/meridian-edge` (public)
- **Purpose:** Lightweight Xray-core VLESS+WS direct edge container image replacing 3x-ui.
- **Stack:** Alpine `3.25.1`, Xray-core `v26.12.22` (sha256 verified), `jq`, `ca-certificates`, `sh` entrypoint, GitHub Actions Buildx -> GHCR.
- **Envelope:** Single port `2054`, external `<subdomain>:80`, CPU `0.1`, RAM `200MB`, non-root `10001:10001`, read-only-rootfs compatible.

## Completed Milestones & Decisions
- Phase 1 scaffolding created (rules, state, changelog, `.gitignore`, `.dockerignore`, `Dockerfile`, `entrypoint.sh`, CI workflow, `README.md`).
- Pinned versions: Alpine `3.25.1`, Xray-core `v26.12.22` (`70d9c5eaee8950b117c1a00ee118ae1e65d3bfd4217c7447a4b37b0cb9d7d34e`).
- Multi-stage build keeps `curl`/`unzip` out of the runtime image; `geoip.dat` only (no `geosite.dat`).
- Outbound kept replaceable (`direct` + `block` only in Phase 1).

## Current State & Blockers
- **Commit:** pending initial push
- **CI Run:** pending
- **Image Tag:** pending (`ghcr.io/vahidrasouli/meridian-edge:1.0.<run_number>`)
- **Image Size / Test Memory:** pending CI measurement
- **Blockers:** none

## Next Steps
- Push initial commit and verify CI smoke tests (a)-(d) pass.
- Update this file and `MODIFICATIONS.md` in a `[skip ci]` commit with verified CI metrics.
- Deploy exact immutable tag on target cloud platform and verify end-to-end from a phone client.
