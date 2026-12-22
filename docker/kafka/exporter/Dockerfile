FROM docker.io/library/golang:1.27-bookworm AS builder

ENV EXPORTER_VERSION 1.12.0

RUN set -ex; \
    mkdir -p /out \
    && git clone --depth 1 --branch "v${EXPORTER_VERSION}" https://github.com/danielqsj/kafka_exporter.git /src/kafka_exporter \
    && cd /src/kafka_exporter \
    && git archive --format=tar.gz --prefix="kafka_exporter-${EXPORTER_VERSION}/" -o /out/exporter.tar.gz HEAD \
    && go get golang.org/x/crypto@v0.62.0 golang.org/x/net@v0.65.0 github.com/klauspost/compress@v1.21.0 \
    && go mod tidy \
    && CGO_ENABLED=0 go build -buildvcs=false -tags netgo \
      -ldflags="-s -w -X github.com/prometheus/common/version.Version=${EXPORTER_VERSION}" \
      -o /out/kafka_exporter .

FROM marketplace.gcr.io/google/debian12@sha256:4e358b576889e32de914e72c63a7194d8b03f8b329656958f1df94f925fb677f

ENV EXPORTER_VERSION 1.12.0

ENV EXPORTER_USER="exporter" \
    EXPORTER_UID="9308" \
    EXPORTER_GROUP="exporter" \
    EXPORTER_GID="9308" \
    EXPORTER_HOME=/opt/exporter

ENV PATH="${PATH}:${EXPORTER_HOME}"

RUN set -ex; \
  apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get upgrade -y \
  && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates curl \
  && rm -rf /var/lib/apt/lists/* \
  && groupadd -r --gid "${EXPORTER_GID}" "${EXPORTER_GROUP}" \
  && useradd -r --uid "${EXPORTER_UID}" --gid "${EXPORTER_GID}" -s /sbin/nologin "${EXPORTER_USER}" \
  && mkdir -p "${EXPORTER_HOME}"

COPY --from=builder /out/kafka_exporter /out/exporter.tar.gz /src/kafka_exporter/LICENSE ${EXPORTER_HOME}/

RUN set -eu \
    && chown -R "${EXPORTER_USER}:${EXPORTER_GROUP}" "${EXPORTER_HOME}" \
    && chmod +x "${EXPORTER_HOME}/kafka_exporter"

EXPOSE 9308
WORKDIR ${EXPORTER_HOME}
USER ${EXPORTER_USER}

ENTRYPOINT ["kafka_exporter"]
