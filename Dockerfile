# Adds license texts and labels to the image produced by Outline's own build.
# It changes nothing about how the server runs.
ARG BASE_IMAGE
FROM ${BASE_IMAGE}
ARG VERSION
ARG UPSTREAM_COMMIT
COPY licenses/ /usr/share/licenses/outline-server-arm64/
LABEL org.opencontainers.image.title="outline-server-arm64" \
      org.opencontainers.image.description="Unofficial ARM64 build of Outline Server (Shadowbox), built from the official source" \
      org.opencontainers.image.source="https://github.com/Aboooooo57/outline-server-arm64" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.licenses="Apache-2.0" \
      io.github.aboooooo57.upstream.commit="${UPSTREAM_COMMIT}"
