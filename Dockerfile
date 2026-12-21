# syntax=docker/dockerfile:1

# ---------------------------------------------------------------------------
# Stage 1: build the "anubis-fetch" CLI (a static Go binary)
#   sadly they also put anubis in-front of the mediawiki API
# ---------------------------------------------------------------------------
FROM golang:1.27 AS anubis-fetch-builder

WORKDIR /src
RUN git clone --depth 1 https://github.com/fzakaria/anubis-fetch.git . \
 && CGO_ENABLED=0 go build -trimpath -ldflags '-s -w' -o /out/anubis-fetch .

# ---------------------------------------------------------------------------
# Stage 2: wiki-dump runtime
# ---------------------------------------------------------------------------
FROM python:3.13-slim

ENV PYTHONUNBUFFERED=1

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates \
      git \
      pandoc \
 && rm -rf /var/lib/apt/lists/*

RUN python3 -m pip install --no-cache-dir requests download-mediawiki>=1.0.2

COPY --from=anubis-fetch-builder /out/anubis-fetch /usr/local/bin/anubis-fetch

COPY scripts/ /app/scripts/
WORKDIR /app

# Usage: docker build -t docs-nftables-wiki-dump .
#        docker run --rm -v "$PWD/dump:/app/dump" docs-nftables-wiki-dump
ENTRYPOINT ["bash", "scripts/download-local.sh"]
