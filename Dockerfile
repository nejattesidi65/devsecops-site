# Image officielle nginx (reconstruite avec les correctifs nginx 1.30.7 de novembre 2026)
# exécutée en utilisateur non privilégié (nginx, UID 101)
FROM nginx:stable-alpine

LABEL org.opencontainers.image.title="cybernova-site" \
      org.opencontainers.image.description="Site statique livré via une chaîne DevSecOps" \
      org.opencontainers.image.licenses="MIT"

# 1. Correctifs des paquets Alpine + suppression de curl (inutile, le healthcheck utilise wget)
# 2. Adaptation de nginx pour tourner sans root : PID et fichiers temporaires dans /tmp
# hadolint ignore=DL3017,DL3018
RUN apk upgrade --no-cache && \
    (apk del --no-cache curl || true) && \
    sed -i '/^user/d' /etc/nginx/nginx.conf && \
    sed -i 's,^pid .*,pid /tmp/nginx.pid;,' /etc/nginx/nginx.conf && \
    sed -i '/^http {/a \    client_body_temp_path /tmp/client_temp;\n    proxy_temp_path /tmp/proxy_temp;\n    fastcgi_temp_path /tmp/fastcgi_temp;\n    uwsgi_temp_path /tmp/uwsgi_temp;\n    scgi_temp_path /tmp/scgi_temp;' /etc/nginx/nginx.conf

# Configuration nginx durcie (en-têtes de sécurité, healthcheck, métriques)
COPY --chown=root:root --chmod=644 nginx/default.conf /etc/nginx/conf.d/default.conf

# Fichiers du site : propriété de root, lecture seule pour nginx
COPY --chown=root:root app/ /usr/share/nginx/html/

# Exécution en utilisateur non privilégié
USER nginx

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1