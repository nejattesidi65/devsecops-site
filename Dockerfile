# Image nginx non privilégiée (utilisateur nginx, UID 101)
FROM nginxinc/nginx-unprivileged:stable-alpine

LABEL org.opencontainers.image.title="cybernova-site" \
      org.opencontainers.image.description="Site statique livré via une chaîne DevSecOps" \
      org.opencontainers.image.licenses="MIT"

# Correctifs de sécurité : mise à jour des paquets Alpine (CVE signalées par Trivy)
# et suppression de curl, inutile ici (le healthcheck utilise wget)
USER root
# hadolint ignore=DL3017,DL3018
RUN apk upgrade --no-cache && \
    (apk del --no-cache curl || true)

# Configuration nginx durcie (en-têtes de sécurité, healthcheck, métriques)
COPY --chown=root:root --chmod=644 nginx/default.conf /etc/nginx/conf.d/default.conf

# Fichiers du site : propriété de root, lecture seule pour nginx
COPY --chown=root:root app/ /usr/share/nginx/html/

# Retour à l'utilisateur non privilégié
USER nginx

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1