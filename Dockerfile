# syntax=docker/dockerfile:1.7

ARG ALPINE_VERSION=3.25.1

FROM alpine:${ALPINE_VERSION} AS downloader

ARG XRAY_VERSION=v26.12.22
ARG XRAY_SHA256=70d9c5eaee8950b117c1a00ee118ae1e65d3bfd4217c7447a4b37b0cb9d7d34e

RUN --mount=type=cache,target=/var/cache/apk \
    apk add --cache-dir /var/cache/apk curl unzip

RUN --mount=type=cache,target=/cache/xray \
    set -eu; \
    ARCHIVE="/cache/xray/Xray-linux-64-${XRAY_VERSION}.zip"; \
    if [ ! -f "$ARCHIVE" ]; then \
        curl -fsSL -o "${ARCHIVE}.tmp" \
            "https://github.com/XTLS/Xray-core/releases/download/${XRAY_VERSION}/Xray-linux-64.zip"; \
        mv "${ARCHIVE}.tmp" "$ARCHIVE"; \
    fi; \
    echo "${XRAY_SHA256}  ${ARCHIVE}" | sha256sum -c -; \
    mkdir -p /out; \
    unzip -q -o "$ARCHIVE" xray geoip.dat LICENSE -d /out; \
    chmod 0755 /out/xray; \
    chmod 0644 /out/geoip.dat /out/LICENSE

FROM alpine:${ALPINE_VERSION}

ARG VERSION=dev
ARG GIT_SHA=unknown
ARG XRAY_VERSION=v26.12.22

LABEL org.opencontainers.image.title="meridian-edge" \
      org.opencontainers.image.description="Lightweight Xray-core VLESS+WS direct edge container image" \
      org.opencontainers.image.source="https://github.com/vahidrasouli/meridian-edge" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${GIT_SHA}" \
      org.opencontainers.image.licenses="MPL-2.0"

RUN --mount=type=cache,target=/var/cache/apk \
    apk add --cache-dir /var/cache/apk ca-certificates jq \
    && addgroup -S -g 10001 xray \
    && adduser -S -D -H -u 10001 -G xray -s /sbin/nologin xray

COPY --from=downloader /out/xray /usr/local/bin/xray
COPY --from=downloader /out/geoip.dat /usr/local/share/xray/geoip.dat
COPY --from=downloader /out/LICENSE /usr/share/licenses/xray/LICENSE
COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh

ENV APP_VERSION="${VERSION}" \
    PORT="2054" \
    WS_PATH="/" \
    WS_HOST="" \
    LOG_LEVEL="warning" \
    GOMAXPROCS="1" \
    GOMEMLIMIT="160MiB" \
    XRAY_LOCATION_ASSET="/usr/local/share/xray"

EXPOSE 2054

USER 10001:10001

HEALTHCHECK --interval=60s --timeout=5s --start-period=10s --retries=3 \
    CMD nc -z 127.0.0.1 "${PORT:-2054}" || exit 1

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
