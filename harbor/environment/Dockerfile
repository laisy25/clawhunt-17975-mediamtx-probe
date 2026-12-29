FROM golang:1.27.5-bookworm@sha256:d545147393d9f53226bb60624f0f53a6173493c9d3eb456ec800e15b9152036e

ENV DEBIAN_FRONTEND=noninteractive \
    GOMODCACHE=/go/pkg/mod \
    GOCACHE=/home/agent/.cache/go-build \
    GOFLAGS=-mod=mod \
    GOPROXY=https://proxy.golang.org,direct

RUN apt-get update \
    && apt-get install -y --no-install-recommends patch \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --uid 1000 agent

WORKDIR /app
COPY workspace/ /app/
RUN go mod download \
    && go build ./internal/playback/... \
    && chown -R agent:agent /app /home/agent

# The agent and the verifier run without network.
ENV GOPROXY=off \
    GOSUMDB=off
