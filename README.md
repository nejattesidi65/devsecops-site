# CyberNova — Projet DevSecOps

Site web statique livré par une chaîne **DevSecOps** complète : conteneur durci,
pipeline CI/CD sécurisé (GitHub Actions) et supervision (Prometheus + Grafana).

## Structure du projet

```
devsecops-site/
├── app/                        # Le site web
│   ├── index.html              # Page principale (Accueil, Services, Pipeline, À propos, Contact)
│   ├── 404.html                # Page d'erreur
│   ├── css/style.css           # Styles (responsive, sans CSS inline)
│   ├── js/main.js              # Menu mobile, lien actif, validation du formulaire
│   └── img/favicon.svg
├── nginx/default.conf          # nginx durci : en-têtes de sécurité, /healthz, /stub_status
├── Dockerfile                  # Image nginx non-root, version figée, HEALTHCHECK
├── docker-compose.yml          # Site + exporter + Prometheus + Grafana
├── monitoring/
│   ├── prometheus/prometheus.yml
│   └── grafana/                # Datasource + dashboard provisionnés automatiquement
├── .github/workflows/ci.yml    # Pipeline DevSecOps
├── .gitleaks.toml  .hadolint.yaml  sonar-project.properties
├── .gitignore  .dockerignore  .env.example
└── README.md
```

## Lancer le projet en local

```bash
cp .env.example .env            # puis changer GRAFANA_ADMIN_PASSWORD
docker compose up -d --build
```

| Service    | URL                           |
|------------|-------------------------------|
| Site       | http://localhost:8080         |
| Prometheus | http://localhost:9090         |
| Grafana    | http://localhost:3000 (dashboard « CyberNova — Supervision nginx ») |

Image seule : `docker build -t cybernova-site . && docker run -p 8080:8080 --read-only --tmpfs /tmp cybernova-site`

## Pipeline CI/CD (`.github/workflows/ci.yml`)

```
push / pull request
   │
   ├── 1. Gitleaks ........ secrets dans l'historique Git
   ├── 2. Hadolint ........ bonnes pratiques du Dockerfile
   ├── 3. SonarCloud ...... analyse statique (SAST) + Quality Gate
   │
   └── 4. Build + scan + test + push (si 1, 2 et 3 réussissent)
         ├── Trivy config ..... misconfigurations (IaC)
         ├── Trivy image ...... rapport SARIF → onglet Security
         ├── Trivy gate ....... échec si CVE CRITICAL/HIGH corrigeable
         ├── Smoke tests ...... HTTP 200, en-têtes, POST=405, /.env=404, UID≠0
         └── Push GHCR ........ uniquement sur main (tags : sha + latest)
```

### Configuration GitHub

1. **SonarCloud** : importer le dépôt sur sonarcloud.io, désactiver l'« Automatic Analysis »,
   créer un token puis l'ajouter dans *Settings → Secrets and variables → Actions* sous le nom
   `SONAR_TOKEN`. Mettre à jour `sonar-project.properties` (projectKey et organization).
   Sans ce secret, l'étape est ignorée avec un avertissement.
2. **GHCR** : aucun secret à ajouter, le `GITHUB_TOKEN` suffit (permission `packages: write`).

## Mesures de sécurité

| Niveau         | Mesure |
|----------------|--------|
| Code           | Pas de script ni de style inline, `textContent` au lieu de `innerHTML` (anti-XSS) |
| Serveur        | CSP stricte, X-Frame-Options, nosniff, Referrer-Policy, Permissions-Policy, `server_tokens off`, seulement GET/HEAD, fichiers cachés bloqués |
| Image          | Base non-root (UID 101), version figée, fichiers appartenant à root (lecture seule pour nginx), HEALTHCHECK, `.dockerignore` |
| Exécution      | `read_only`, `cap_drop: ALL`, `no-new-privileges`, port des métriques non publié, Prometheus/Grafana sur 127.0.0.1 |
| Secrets        | `.env` ignoré par Git, `.env.example` sans vraies valeurs, Gitleaks dans la CI |
| Pipeline       | Permissions minimales du `GITHUB_TOKEN`, publication seulement après tous les contrôles |

> Amélioration possible : figer les actions GitHub tierces sur un SHA de commit au lieu d'un tag
> (protection contre la compromission d'un tag d'action).
