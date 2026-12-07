# Image nginx non privilégiée (utilisateur nginx, UID 101), version figée
FROM nginxinc/nginx-unprivileged:1.29-alpine

LABEL org.opencontainers.image.title="cybernova-site" \
      org.opencontainers.image.description="Site statique livré via une chaîne DevSecOps" \
      org.opencontainers.image.licenses="MIT"

# Configuration nginx durcie (en-têtes de sécurité, healthcheck, métriques)
COPY --chown=root:root --chmod=644 nginx/default.conf /etc/nginx/conf.d/default.conf

# Fichiers du site : propriété de root, lecture seule pour nginx
COPY --chown=root:root app/ /usr/share/nginx/html/

USER nginx

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1
