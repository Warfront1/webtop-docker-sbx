# syntax=docker/dockerfile:1
ARG BASE_IMAGE=docker.io/warfront1pub/webtop-docker-sbx:latest
FROM ${BASE_IMAGE}

ARG OPENCODE_VERSION
ARG OPENCODE_SHA256_AMD64
ARG OPENCODE_SHA256_ARM64
ARG TARGETARCH

# The desktop session uses /config as HOME, so install the CLI system-wide.
USER root
COPY opencode-config-merge.sh /usr/local/bin/opencode-config-merge
RUN set -eux; \
    chmod 0755 /usr/local/bin/opencode-config-merge; \
    case "${TARGETARCH}" in \
      amd64) target=x64; checksum="${OPENCODE_SHA256_AMD64}" ;; \
      arm64) target=arm64; checksum="${OPENCODE_SHA256_ARM64}" ;; \
      *) echo "unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/anomalyco/opencode/releases/download/v${OPENCODE_VERSION}/opencode-linux-${target}.tar.gz" -o /tmp/opencode.tar.gz; \
    echo "${checksum}  /tmp/opencode.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/opencode.tar.gz -C /tmp; \
    install -m 0755 /tmp/opencode /usr/local/bin/opencode; \
    rm -f /tmp/opencode.tar.gz /tmp/opencode
USER agent
