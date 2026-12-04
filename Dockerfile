FROM cgr.dev/chainguard/wolfi-base:latest AS builder

RUN apk update && \
    apk add --no-cache \
        nodejs-26 \
        npm \
        build-base \
        python-3

WORKDIR /app

RUN npm install -g --prefix /usr/local --allow-scripts=re2 renovate @renovatebot/osv-offline-db

FROM cgr.dev/chainguard/wolfi-base:latest

ENV RENOVATE_BINARY_SOURCE=global

WORKDIR /usr/src/app

RUN apk update && \
    apk add --no-cache \
        ca-certificates \
        curl \
        nodejs-26 \
        git \
        openssh-client \
        go-1.27 \
        python-3.15 \
        py3.15-pip \
        openjdk-27-jre \
        maven \
        gradle \
        docker

COPY --from=builder /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN mkdir -p /usr/local/bin && \
    ln -s /usr/local/lib/node_modules/renovate/dist/renovate.js /usr/local/bin/renovate

ENV OSV_OFFLINE_DISABLE_DOWNLOAD=true
ENV OSV_OFFLINE_ROOT_DIR=/usr/local/lib/node_modules/@renovatebot/osv-offline-db

ENTRYPOINT ["/usr/local/bin/renovate"]
