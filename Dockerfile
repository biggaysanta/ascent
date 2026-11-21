FROM node:24-bookworm

ARG HUGO_VERSION=0.170.0
ARG TARGETARCH

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl tar \
    && case "${TARGETARCH:-amd64}" in \
      amd64) HUGO_ARCH=amd64 ;; \
      arm64) HUGO_ARCH=arm64 ;; \
      *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac \
    && curl -fsSL "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_extended_${HUGO_VERSION}_linux-${HUGO_ARCH}.tar.gz" \
      | tar -xz -C /usr/local/bin hugo \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

COPY package.json package-lock.json ./
RUN npm install --global npm@12.2.3 \
    && npm ci

COPY . .

ENV HUGO_CACHEDIR=/tmp/hugo_cache
EXPOSE 1313 5173

CMD ["sh", "-c", "npx --yes concurrently 'hugo server -D --bind 0.0.0.0' 'vp dev --host 0.0.0.0'"]
