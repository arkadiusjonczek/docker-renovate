FROM cgr.dev/chainguard/wolfi-base:latest AS builder

RUN apk update && \
    apk add --no-cache \
        nodejs-26 \
        npm \
        build-base \
        python-3 \
        curl

WORKDIR /app

ARG TARGETARCH

RUN if [ "$TARGETARCH" = "amd64" ]; then \
  npm install -g --prefix /usr/local --allow-scripts=re2 renovate @renovatebot/osv-offline \
else \
  npm install -g --prefix /usr/local renovate @renovatebot/osv-offline; \
fi

RUN mkdir -p /var/lib/osv-offline && \
    curl -fL "https://github.com/renovatebot/osv-offline/releases/latest/download/osv-offline.zip" -o /tmp/osv-offline.zip && \
    unzip -o /tmp/osv-offline.zip -d /var/lib/osv-offline && \
    rm /tmp/osv-offline.zip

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

COPY --from=builder /var/lib/osv-offline /var/lib/osv-offline

ENV OSV_OFFLINE_DISABLE_DOWNLOAD=true
ENV OSV_OFFLINE_ROOT_DIR=/var/lib/osv-offline

ENTRYPOINT ["/usr/local/bin/renovate"]
