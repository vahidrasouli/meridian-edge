# meridian-edge Project Rules

Internal project rules only. Global rules live in Antigravity global `GEMINI.md` and are not duplicated here.

## Communication
- Reply in concise English; keep technical identifiers exact.

## Architecture
- Single container port: `2054` (configurable via `PORT`).
- External exposure: platform assigns a changing subdomain on port `80` behind its edge proxy.
- Protocol: VLESS over WebSocket, `security=none`, `decryption=none`.
- `WS_HOST` validation MUST remain optional because the platform subdomain changes with the app name.
- Outbound MUST remain replaceable for later phases; Phase 1 implements `direct` (`freedom` with `tcpNoDelay: true`) and `block` (`blackhole` for `geoip:private`) only.
- No panel, no API, no stats, no access log.

## Resource Envelope & Runtime
- Target container limits: CPU `0.1`, RAM `200MB`, small disk.
- Defaults: `GOMAXPROCS=1`, `GOMEMLIMIT=160MiB`, `LOG_LEVEL=warning`.
- Read-only rootfs compatible: no runtime cache/temp writes except generated config in `/tmp`.
- Single process: `entrypoint.sh` validates config with `xray run -test` and `exec`s `xray` as PID 1 (no lingering shell, jq, or supervisor).
- Non-root user (`10001:10001`).

## CI & Caching
- Build with Buildx `cache-from: type=gha` and `cache-to: type=gha,mode=max`.
- Use BuildKit cache mounts for `apk` and Xray download; keep stable layers first.
- Build the image ONCE (`--load`, `VERSION=1.0.<run_number>`), smoke-test that exact image, then retag and push the same digest.
- Smoke-test client runs from the same image (override entrypoint/config); no second Xray download.
- Workflow triggers only on `Dockerfile`, `entrypoint.sh`, and `.github/workflows/docker.yml` (`*.md` ignored).
- Inspect CI via `gh` CLI only with surgical failed-log tails; no browser.

## Deployment & Secrets
- Deploy ALWAYS by exact immutable version tag (`1.0.<run_number>`), NEVER `:latest`.
- Secrets (e.g., `UUID`) are injected only via environment variables; never hardcoded, logged, or committed.

## Roadmap
1. Phase 1 (current): Lightweight Xray VLESS+WS direct edge image.
2. Phase 2: Chain outbound via external Xray config.
3. Phase 3: WARP core in the same container.
4. Phase 4: Client-app API automation.

## Definition of Done
- CI workflow is green, including all smoke tests (a)-(d).
- `PROJECT_STATE.md` and `MODIFICATIONS.md` are synced in a post-green `[skip ci]` commit.
- Real platform and phone verification are marked `[LIMITATION/ASSUMPTION]` until actually run.
