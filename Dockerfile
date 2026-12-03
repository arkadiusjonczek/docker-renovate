FROM cgr.dev/chainguard/wolfi-base:latest AS builder

RUN apk update && \
    apk add --no-cache \
        nodejs-26 \
        npm \
        build-base \
        python3 \
        re2-dev

WORKDIR /app

RUN npm install -g --prefix /usr/local renovate @renovatebot/osv-offline && \
    RE2_DOWNLOAD_FORCE_BUILD=1 npm install -g --prefix /usr/local re2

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
        docker \
        re2

COPY --from=builder /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN mkdir -p /usr/local/bin && \
    ln -s /usr/local/lib/node_modules/renovate/dist/renovate.js /usr/local/bin/renovate

ENTRYPOINT ["/usr/local/bin/renovate"]
