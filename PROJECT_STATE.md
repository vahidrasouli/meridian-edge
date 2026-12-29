# Project State

## Overview & Stack
- **Repo:** `vahidrasouli/meridian-edge` (public)
- **Purpose:** Lightweight Xray-core VLESS+WS direct edge container image replacing 3x-ui.
- **Stack:** Alpine `3.25.1`, Xray-core `v26.12.22` (sha256 verified), `jq`, `ca-certificates`, `sh` entrypoint, GitHub Actions Buildx -> GHCR.
- **Envelope:** Single port `2054`, external `<subdomain>:80`, CPU `0.1`, RAM `200MB`, non-root `10001:10001`, read-only-rootfs compatible.

## Completed Milestones & Decisions
- Phase 1 complete: lightweight Xray VLESS+WS direct edge image, CI build/smoke-test/publish pipeline, rules, docs.
- Pinned versions: Alpine `3.25.1`, Xray-core `v26.12.22` (`70d9c5eaee8950b117c1a00ee118ae1e65d3bfd4217c7447a4b37b0cb9d7d34e`).
- Multi-stage build keeps `curl`/`unzip` out of the runtime image; `geoip.dat` only (no `geosite.dat`); Xray `LICENSE` retained.
- Outbound kept replaceable (`direct` + `block` only in Phase 1).
- Smoke-test client updated to flat VLESS outbound settings (Xray `v26.12.22` removed `settings.vnext`).

## Current State & Blockers
- **Commit (image):** `ad023f5`
- **CI Run:** `52622354113` (green, `51s`)
- **Image Tag:** `ghcr.io/vahidrasouli/meridian-edge:1.0.2` (`:sha-ad023f5`, `:latest` pointer)
- **Digest:** `sha256:22b8b28e6321e88b8c3aefdd034877ac22cf21a2882205169f92b09546733136`
- **Package Visibility:** PUBLIC (`HTTP 200` anonymous manifest check)
- **Image Size:** `19,528,328` bytes (~`19.5 MB` compressed / `69.9 MB` unpacked)
- **Test Memory (`--cpus=0.1 --memory=200m`):** `5.992MiB / 200MiB` (`3.00%`) test (a); `6.145MiB / 200MiB` (`3.07%`) test (b)
- **Blockers:** none in CI.
- **Unverified `[LIMITATION/ASSUMPTION]`:** Real cloud platform deployment behind `<subdomain>:80` and end-to-end phone client test not yet run. Xray `v26.12.22` logs deprecation warnings for WebSocket transport and `blackhole` outbound (both still functional).

## Next Steps
- Deploy `ghcr.io/vahidrasouli/meridian-edge:1.0.2` on the target platform with `UUID` set and `WS_HOST` unset.
- Verify live connection from a phone client on `<subdomain>:80`.
- Phase 2 (future): Chain outbound via external Xray config.
