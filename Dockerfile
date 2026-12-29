# Multi-stage build for efficient container size
FROM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS builder

ARG VERSION="unknown"
ARG COMMIT_SHA="unknown"
ARG BUILD_DATE="unknown"

WORKDIR /app

COPY package*.json ./
RUN npm ci --ignore-scripts

COPY . .
RUN npm run build
RUN npm prune --omit=dev

FROM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS production

RUN apk -U upgrade --no-cache

RUN addgroup -g 1001 -S customerthermometer && \
    adduser -S customerthermometer -u 1001 -G customerthermometer

WORKDIR /app

COPY --from=builder /app/package.json ./
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules

RUN mkdir -p /app/logs && chown -R customerthermometer:customerthermometer /app

# Remove bundled npm/npx from the runtime image - not needed at runtime; CMD
# runs node directly, and this trims a class of Trivy findings against npm's
# own bundled dependencies in the base image.
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx

USER customerthermometer

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8080/health || exit 1

ENV NODE_ENV=production
ENV LOG_LEVEL=info
ENV MCP_TRANSPORT=http
ENV MCP_HTTP_PORT=8080
# All interfaces inside the container. Startup still refuses to listen unless
# CONDUIT_S2S_SECRET is a real secret (empty values and known placeholders
# exit). MCP_ALLOW_INSECURE_DEV=1 forces 127.0.0.1 even when this is 0.0.0.0.
ENV MCP_HTTP_HOST=0.0.0.0
# Gateway mode reads the API key from X-CustomerThermometer-Api-Key only.
ENV AUTH_MODE=gateway

CMD ["node", "dist/http.js"]

ARG VERSION="unknown"
ARG COMMIT_SHA="unknown"
ARG BUILD_DATE="unknown"

LABEL io.modelcontextprotocol.server.name="io.github.WYRE-AI/customer-thermometer-mcp"
LABEL maintainer="engineering@wyre.ai"
LABEL version="${VERSION}"
LABEL description="Customer Thermometer MCP Server - Model Context Protocol server for Customer Thermometer's customer feedback / NPS survey API"
LABEL org.opencontainers.image.title="customer-thermometer-mcp"
LABEL org.opencontainers.image.description="Model Context Protocol server for Customer Thermometer's customer feedback / NPS survey API"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.created="${BUILD_DATE}"
LABEL org.opencontainers.image.revision="${COMMIT_SHA}"
LABEL org.opencontainers.image.source="https://github.com/WYRE-AI/customer-thermometer-mcp"
LABEL org.opencontainers.image.documentation="https://github.com/WYRE-AI/customer-thermometer-mcp/blob/main/README.md"
LABEL org.opencontainers.image.url="https://github.com/WYRE-AI/customer-thermometer-mcp/pkgs/container/customer-thermometer-mcp"
LABEL org.opencontainers.image.vendor="Wyre Technology"
LABEL org.opencontainers.image.licenses="Apache-2.0"
