FROM docker.io/library/golang:1.27-bookworm AS builder

ENV PUSHGATEWAY_VERSION 1.11.4

RUN set -x && \
    mkdir -p /out && \
    git clone --depth 1 --branch "v${PUSHGATEWAY_VERSION}" https://github.com/prometheus/pushgateway.git /src/pushgateway && \
    cd /src/pushgateway && \
    go get golang.org/x/crypto@v0.60.0 golang.org/x/net@v0.63.0 && \
    go mod tidy && \
    CGO_ENABLED=0 go build -buildvcs=false -tags netgo \
      -ldflags="-s -w -X github.com/prometheus/common/version.Version=${PUSHGATEWAY_VERSION}" \
      -o /out/pushgateway .

FROM marketplace.gcr.io/google/debian12@sha256:5bf5e3d1f13582b7ccc08efdbb6b26ba15f308945bd7ba1c8f5de34bce96a199

ENV PUSHGATEWAY_VERSION 1.11.4

ENV C2D_RELEASE=${PUSHGATEWAY_VERSION}

RUN set -x && \
    apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get upgrade -y && \
    apt-get install -y --only-upgrade libgnutls30 libpcre2-8-0 perl perl-base zlib1g && \
    mkdir -p /usr/share/doc/pushgateway /pushgateway && \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /out/pushgateway /bin/pushgateway
COPY --from=builder /src/pushgateway/LICENSE /usr/share/doc/pushgateway/LICENSE

EXPOSE     9091
WORKDIR    /prometheus
ENTRYPOINT [ "/bin/pushgateway" ]
