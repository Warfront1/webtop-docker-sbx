# syntax=docker/dockerfile:1
FROM docker.io/linuxserver/webtop:ubuntu-xfce@sha256:eea1ac1fc08104b9d69684985c2e2d3795173573ce5c50e98b0c965450c4bf71

# Transitional fallback for runtimes without dockerd@1 support.
# Remove this label and the socket-permission hook once dockerd@1 is used.
LABEL com.docker.sandboxes.start-docker="true"

# Keep the CLI, Buildx, Compose, and daemon toolset on one Docker release.
COPY --from=docker.io/docker:29.10.2-dind@sha256:2e5afaf0dca61bfd7da2939d4d446772b9fdcd2f9da0d18a4613d4a454dfb30c \
  /usr/local/bin/docker \
  /usr/local/bin/dockerd \
  /usr/local/bin/containerd-shim-runc-v2 \
  /usr/local/bin/ctr \
  /usr/local/bin/runc \
  /usr/local/bin/docker-proxy \
  /usr/local/bin/docker-init \
  /usr/local/bin/
COPY --from=docker.io/docker:29.10.2-dind@sha256:2e5afaf0dca61bfd7da2939d4d446772b9fdcd2f9da0d18a4613d4a454dfb30c \
  /usr/local/libexec/docker/cli-plugins/ \
  /usr/local/lib/docker/cli-plugins/
COPY start-webtop.sh /usr/local/bin/start-webtop

ENV HOME=/home/agent \
    START_DOCKER=false \
    PIXELFLUX_WAYLAND=false

# Docker Sandboxes expects a non-root "agent" user with UID/GID 1000.
# The pinned Webtop base reserves that identity for dockremap. Rename it
# rather than changing Webtop's abc account; fail if the base changes.
RUN set -eux; \
    chmod 0755 /usr/local/bin/start-webtop; \
    [ "$(id -u dockremap)" = 1000 ] && [ "$(id -g dockremap)" = 1000 ] || { echo "expected dockremap UID/GID 1000 in pinned Webtop base" >&2; exit 1; }; \
    usermod --login agent --home /home/agent dockremap; \
    groupmod --new-name agent dockremap; \
    usermod --shell /bin/bash agent; \
    usermod --append --groups sudo agent; \
    printf 'agent ALL=(ALL) NOPASSWD:ALL\n' > /etc/sudoers.d/agent; \
    chmod 0440 /etc/sudoers.d/agent; \
    mkdir -p /home/agent/workspace /config /tmp/.X11-unix; \
    chmod 1777 /tmp/.X11-unix; \
    chown -R agent:agent /home/agent /config; \
    touch /etc/sandbox-persistent.sh; \
    chown agent:agent /etc/sandbox-persistent.sh; \
    printf '. /etc/sandbox-persistent.sh\n' > /etc/profile.d/sandbox-persistent.sh

# The sandbox runtime can restrict Chromium's own namespace sandbox. Use a
# profile outside Webtop's inherited /config volume and pass the flags through
# Chromium's supported configuration hook.
RUN printf '%s\n' 'export CHROMIUM_FLAGS="$CHROMIUM_FLAGS --no-sandbox --test-type --user-data-dir=/home/agent/.config/chromium"' > /etc/chromium.d/99-sandbox-browser; \
    mkdir -p /home/agent/.config/chromium; \
    chown -R agent:agent /home/agent/.config

ENV BASH_ENV=/etc/sandbox-persistent.sh
USER agent
WORKDIR /home/agent/workspace
ENTRYPOINT ["/bin/bash"]
CMD ["-l"]