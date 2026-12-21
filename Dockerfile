# syntax=docker/dockerfile:1
# Cross-compile the static Go binary from the builder platform for TARGETARCH.
FROM --platform=$BUILDPLATFORM golang:1.27-bookworm AS builder

WORKDIR /src
COPY go.mod go.sum ./
ENV GOTOOLCHAIN=auto
RUN go mod download

COPY main.go ./
COPY internal/ ./internal/

ARG TARGETOS=linux
ARG TARGETARCH
ENV CGO_ENABLED=0
RUN GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -ldflags="-s -w" -o /out/shadowschema main.go

# Fetch and patch the OpenAPI Generator CLI jar used by /generate-sdk. The fat jar shades Guava
# 32.1.3 (CVE-2026-102554) and handlebars 4.3.1 (CVE-2026-55760), so strip the embedded copies and
# ship patched Guava 33.7.2 and handlebars 4.5.2 ahead of it on the classpath.
FROM debian:bookworm-slim AS sdkgen
ARG OPENAPI_GENERATOR_VERSION=7.28.0
ARG OPENAPI_GENERATOR_SHA256=5790e99b92fb0d3c423aebe524222fbb7b835e7088bafcc4f241f93f73845b00
ARG GUAVA_VERSION=33.7.2-jre
ARG GUAVA_SHA256=b530942257fb935f8b2cfaa5f8eb5bd59c555fd8e8d01b8ce98912e077ea606c
ARG HANDLEBARS_VERSION=4.5.2
ARG HANDLEBARS_SHA256=86355b9fb8e79e6648012f013165dd471b405f37f1a770e6d239db7a6916ff78
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl zip unzip \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /gen
RUN curl -fsSL -o openapi-generator-cli.jar \
        "https://repo1.maven.org/maven2/org/openapitools/openapi-generator-cli/${OPENAPI_GENERATOR_VERSION}/openapi-generator-cli-${OPENAPI_GENERATOR_VERSION}.jar" \
    && echo "${OPENAPI_GENERATOR_SHA256}  openapi-generator-cli.jar" | sha256sum -c - \
    && curl -fsSL -o guava.jar \
        "https://repo1.maven.org/maven2/com/google/guava/guava/${GUAVA_VERSION}/guava-${GUAVA_VERSION}.jar" \
    && echo "${GUAVA_SHA256}  guava.jar" | sha256sum -c - \
    && curl -fsSL -o handlebars.jar \
        "https://repo1.maven.org/maven2/com/github/jknack/handlebars/${HANDLEBARS_VERSION}/handlebars-${HANDLEBARS_VERSION}.jar" \
    && echo "${HANDLEBARS_SHA256}  handlebars.jar" | sha256sum -c - \
    && { unzip -Z1 guava.jar | grep -E '^com/google/common/.*[^/]$'; \
         unzip -Z1 handlebars.jar | grep -E '^(com/.*|[^/]+\.js)$' | grep -v '/$'; \
         echo 'META-INF/maven/com.google.guava/guava/*'; \
         echo 'META-INF/maven/com.github.jknack/handlebars/*'; } > patched-entries.txt \
    && zip -q -d openapi-generator-cli.jar -@ < patched-entries.txt

FROM debian:bookworm-slim

# SDK generation (/generate-sdk) shells out to `openapi-generator-cli`. Ship the generator jar
# directly (run with the JRE) instead of Node.js/npm/npx, which removes the npm-bundled
# dependency CVEs from the runtime image.
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    default-jre-headless \
    && rm -rf /var/lib/apt/lists/*

COPY --from=sdkgen /gen/openapi-generator-cli.jar /gen/guava.jar /gen/handlebars.jar /opt/openapi-generator/
RUN printf '#!/bin/sh\nexec java -cp /opt/openapi-generator/guava.jar:/opt/openapi-generator/handlebars.jar:/opt/openapi-generator/openapi-generator-cli.jar org.openapitools.codegen.OpenAPIGenerator "$@"\n' > /usr/local/bin/openapi-generator-cli \
    && chmod 0755 /usr/local/bin/openapi-generator-cli

WORKDIR /app

COPY --from=builder /out/shadowschema /app/shadowschema

RUN mkdir -p /app/certs

VOLUME ["/app/certs"]

EXPOSE 38080 38081

ENTRYPOINT ["/app/shadowschema"]