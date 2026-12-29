# Modifications

Change log, newest first. Entries are added after CI verification passes in a `[skip ci]` commit.

## 2026-12-30 — `1.0.2` (`sha-ad023f5`)
- **Commit:** `45aab44`, `ad023f5`
- **Files:** `.gitignore`, `.dockerignore`, `.agents/rules/project.md`, `PROJECT_STATE.md`, `MODIFICATIONS.md`, `README.md`, `Dockerfile`, `entrypoint.sh`, `.github/workflows/docker.yml`
- **Reason:** Initial Phase 1 implementation of lightweight Xray-core VLESS+WS direct edge image and CI build/smoke-test/publish pipeline; fixed smoke-test client config in `ad023f5` to use Xray `v26.12.22` flat VLESS outbound settings.
- **Verification:** CI run `52622354113` green (`51s`). Image size `19,528,328` bytes (`69.9 MB` unpacked). Smoke tests passed on `--cpus=0.1 --memory=200m --read-only`: (a) `WS_PATH=/test` + `WS_HOST` set (`5.992MiB`), (b) `WS_PATH=/` + `WS_HOST` unset (`6.145MiB`), (c) wrong WS path rejected, (d) missing UUID rejected. All tags share `sha256:22b8b28e6321e88b8c3aefdd034877ac22cf21a2882205169f92b09546733136`. Package verified publicly pullable (`HTTP 200`).
- **Rollback tag:** none (initial release)
