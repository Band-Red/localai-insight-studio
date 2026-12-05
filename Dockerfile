# syntax=docker/dockerfile:1
# =============================================================
# Stage 1: Builder (Multi-stage build to minimize final image)
# =============================================================
FROM node:22-alpine AS builder

WORKDIR /app

# Copy package manifests first for layer caching
COPY package.json package-lock.json ./

# Install dependencies cleanly
RUN npm ci --ignore-scripts

# Copy source files (protected by .dockerignore)
COPY tsconfig.json webpack.config.js global.css index.html ./
COPY src/ ./src/

# Build the web/renderer bundle
RUN npm run build:web

# =============================================================
# Stage 2: Production Runtime (Minimal, Non-Root, Hardened)
# =============================================================
FROM nginx:1.27-alpine AS production

# Create non-root user and group
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Remove default nginx config and static files
RUN rm -rf /usr/share/nginx/html/*

# Copy built assets from builder stage
COPY --from=builder /app/dist-web /usr/share/nginx/html

# Configure nginx to run on unprivileged port 8080 as non-root
RUN sed -i 's/listen\s*80;/listen 8080;/g' /etc/nginx/conf.d/default.conf && \
    chown -R appuser:appgroup /usr/share/nginx/html /var/cache/nginx /var/log/nginx /etc/nginx/conf.d && \
    touch /var/run/nginx.pid && \
    chown -R appuser:appgroup /var/run/nginx.pid

# Switch to non-root user
USER appuser

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
