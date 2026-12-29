#!/bin/sh
set -eu

PORT="${PORT:-2054}"
WS_PATH="${WS_PATH:-/}"
WS_HOST="${WS_HOST:-}"
LOG_LEVEL="${LOG_LEVEL:-warning}"
export GOMAXPROCS="${GOMAXPROCS:-1}"
export GOMEMLIMIT="${GOMEMLIMIT:-160MiB}"

CONFIG_FILE="/tmp/config.json"

fail() {
    echo "meridian-edge: error: $1" >&2
    exit 1
}

# Validate required UUID without ever printing its value.
if [ -z "${UUID:-}" ]; then
    fail "UUID environment variable is required"
fi

if ! printf '%s' "$UUID" | grep -Eq '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'; then
    fail "UUID format is invalid (expected 8-4-4-4-12 hex)"
fi

# Validate PORT.
if ! printf '%s' "$PORT" | grep -Eq '^[0-9]+$' || [ "$PORT" -lt 1 ] || [ "$PORT" -gt 65535 ]; then
    fail "PORT must be an integer between 1 and 65535"
fi

# Validate WS_PATH.
case "$WS_PATH" in
    /*) ;;
    *) fail "WS_PATH must start with /" ;;
esac

# Validate LOG_LEVEL.
case "$LOG_LEVEL" in
    debug|info|warning|error|none) ;;
    *) fail "LOG_LEVEL must be one of: debug, info, warning, error, none" ;;
esac

# Print startup version banner (never print UUID or env values).
XRAY_VER="$(xray version 2>/dev/null | head -n 1 || echo "xray unknown")"
echo "meridian-edge ${APP_VERSION:-dev} (${XRAY_VER})"

# Generate minimal Xray config in /tmp (read-only rootfs compatible).
jq -n \
    --argjson port "$PORT" \
    --arg uuid "$UUID" \
    --arg ws_path "$WS_PATH" \
    --arg ws_host "$WS_HOST" \
    --arg log_level "$LOG_LEVEL" \
    '{
      log: {
        loglevel: $log_level,
        access: "none"
      },
      inbounds: [
        {
          listen: "0.0.0.0",
          port: $port,
          protocol: "vless",
          settings: {
            clients: [
              { id: $uuid }
            ],
            decryption: "none"
          },
          streamSettings: {
            network: "ws",
            security: "none",
            wsSettings: (
              if $ws_host != "" then
                { path: $ws_path, host: $ws_host }
              else
                { path: $ws_path }
              end
            )
          },
          sniffing: {
            enabled: true,
            destOverride: ["http", "tls"]
          }
        }
      ],
      outbounds: [
        {
          tag: "direct",
          protocol: "freedom",
          streamSettings: {
            sockopt: {
              tcpNoDelay: true
            }
          }
        },
        {
          tag: "block",
          protocol: "blackhole"
        }
      ],
      routing: {
        domainStrategy: "AsIs",
        rules: [
          {
            type: "field",
            ip: ["geoip:private"],
            outboundTag: "block"
          }
        ]
      }
    }' > "$CONFIG_FILE"

xray run -test -config "$CONFIG_FILE" >/dev/null

exec xray run -config "$CONFIG_FILE"
