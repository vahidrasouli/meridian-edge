# meridian-edge

Lightweight Xray-core VLESS+WS direct edge container image for low-resource cloud containers (`0.1` CPU, `200MB` RAM).

## Deploy

Always deploy by exact immutable version tag (never `:latest`) so platform image caches cannot serve a stale image:

```text
ghcr.io/vahidrasouli/meridian-edge:1.0.<run_number>
```

1. Create a container app from the exact GHCR version tag above.
2. Expose container port `2054` (or your custom `PORT`).
3. Set the required `UUID` environment variable (generate one with `uuidgen` or `xray uuid`).
4. Leave `WS_HOST` unset unless you want strict WebSocket `Host` header validation (most PaaS platforms assign a changing subdomain).
5. Connect using the client template below on external port `80`.

## Environment Variables

| Variable | Required | Default | Description |
| --- | --- | --- | --- |
| `UUID` | Yes | — | Client VLESS UUID (`8-4-4-4-12` hex). Startup fails if missing or invalid. |
| `PORT` | No | `2054` | Listening port inside the container (`1`–`65535`). |
| `WS_PATH` | No | `/` | WebSocket path (must start with `/`). |
| `WS_HOST` | No | unset | Optional WebSocket `Host` header (`wsSettings.host`). Omit when the platform subdomain can change. |
| `LOG_LEVEL` | No | `warning` | Xray log level: `debug`, `info`, `warning`, `error`, or `none`. |
| `GOMAXPROCS` | No | `1` | Go runtime max OS threads. |
| `GOMEMLIMIT` | No | `160MiB` | Go runtime soft memory limit for a `200MB` container. |

## Client Template

```text
vless://UUID@SUBDOMAIN:80?path=%2F&security=none&encryption=none&host=SUBDOMAIN&type=ws
```

Replace `UUID` and `SUBDOMAIN` with your deployed values.

## Runtime Characteristics

- Alpine base with pinned Xray-core binary (SHA-256 verified at build time), `ca-certificates`, `jq`, and `geoip.dat` only.
- Xray license file preserved at `/usr/share/licenses/xray/LICENSE`.
- Single process: `entrypoint.sh` generates `/tmp/config.json`, validates it with `xray run -test`, and `exec`s `xray` as PID 1.
- Non-root user (`10001:10001`), compatible with a read-only root filesystem (with writable `/tmp`).
- No panel, no API, no stats, no access log.
- Routing blocks `geoip:private` via `blackhole`; all other traffic exits via `direct` (`freedom` with `tcpNoDelay: true`).

## Roadmap

- Phase 1 (current): Lightweight Xray VLESS+WS direct edge image.
- Phase 2 (not implemented): Chain outbound via external Xray config.
- Phase 3 (not implemented): WARP core in the same container.
- Phase 4 (not implemented): Client-app API automation.
