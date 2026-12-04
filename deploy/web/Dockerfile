# Image of the IUMEC web app (PWA) that Coolify runs.
#
# The CI builds the app first (flutter build web) and this image only serves
# build/web with nginx, so it builds in seconds. Build it from the repo root:
#   flutter build web --release
#   docker build -f deploy/web/Dockerfile -t iumec-web .
FROM nginx:1.27-alpine

COPY deploy/web/nginx.conf /etc/nginx/conf.d/default.conf
COPY deploy/web/security-headers.conf /etc/nginx/snippets/security-headers.conf
COPY build/web /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO /dev/null http://127.0.0.1/healthz || exit 1
