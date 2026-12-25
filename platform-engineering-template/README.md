# Template Backstage — Platform Engineering

Template Scaffolder Backstage destiné à générer automatiquement une **Internal Developer Platform** pour une application microservices **Next.js (frontend) + Express (backend)** déployée sur **K3S** via **ArgoCD**, conformément à l’activité finale.

## État d’avancement

| Tâche | Statut |
| --- | --- |
| 1.1 Structure du repository, conventions, paramètres communs | ✅ |
| 1.2 `template.yaml` complet (formulaire, validation, steps, outputs) | ✅ |
| 1.3 Documentation technique / TechDocs | ✅ |
| 2.1 Création automatique du dépôt GitLab (module Scaffolder GitLab) | ⏳ |
| 2 → 13 Génération app, Ansible, Helm, CI/CD, sécurité, observabilité, GitOps, validation | ⏳ |

## Arborescence

```text
platform-engineering-template/
├── template.yaml                 # Descripteur Scaffolder complet (formulaire, validation, steps, outputs)
├── CONVENTIONS.md                # Conventions de nommage (app, composants, namespaces, images, Harbor…)
├── PARAMETERS.md                 # Catalogue des paramètres communs du formulaire Backstage
├── README.md                     # Ce fichier
├── docs/                         # TechDocs du template lui-même
│   ├── mkdocs.yml
│   └── docs/
│       ├── index.md
│       ├── architecture.md
│       ├── usage.md
│       ├── parameters.md
│       ├── conventions.md
│       └── validation.md
├── scripts/                      # Scripts de maintenance / validation du template
│   └── validate-template.sh
└── skeleton/                     # Arborescence générée dans le dépôt applicatif
    ├── catalog-info.yaml.njk     # Entités Backstage (System, Components, Resource, API)
    ├── platform-config.yaml.njk  # Source de vérité unique des noms calculés
    ├── README.md.njk
    ├── mkdocs.yml.njk
    ├── docs/
    │   ├── index.md.njk
    │   ├── architecture.md.njk
    │   └── usage.md.njk
    ├── apps/
    │   ├── frontend/             # Microservice Next.js (T2.2)
    │   └── backend/              # Microservice Express (T2.2)
    ├── ansible/                  # Inventaires, playbooks, rôles, vars, templates (T3)
    │   ├── inventories/
    │   ├── playbooks/
    │   ├── group_vars/
    │   ├── roles/
    │   └── templates/
    ├── charts/
    │   ├── frontend/             # Chart Helm frontend (T4.1)
    │   └── backend/              # Chart Helm backend (T4.2)
    ├── ci/
    │   ├── github/               # GitHub Actions (T5.2)
    │   ├── gitlab/               # GitLab CI/CD (T5.3)
    │   └── jenkins/              # Jenkinsfile (T5.4)
    ├── gitops/
    │   ├── apps/                 # Applications ArgoCD (T11.1)
    │   └── environments/         # values par environnement (T4.3)
    ├── observability/
    │   ├── prometheus/           # Scrape / ServiceMonitor (T10.1)
    │   ├── grafana/              # Dashboard dédié (T10.2)
    │   └── opentelemetry/        # Collector + instrumentation (T10.3)
    ├── security/                 # Snyk, Trivy, Checkov, GitGuardian (T6.2)
    └── scripts/                  # Scripts d’exploitation générés
```

## Intégration dans la stack Backstage locale

Le template est monté dans le conteneur `backstage` via `docker-compose.yml` (`./platform-engineering-template:/app/platform-engineering-template`) et déclaré comme location de catalogue dans `app-config.production.yaml`.

Après `docker compose up -d`, vérifier :

```bash
TOKEN=$(curl -s -X POST http://localhost:7007/api/auth/guest/refresh \
  -H 'Content-Type: application/json' -d '{}' | jq -r .backstageIdentity.token)
curl -s -H "Authorization: Bearer $TOKEN" \
  http://localhost:7007/api/catalog/entities/by-name/template/default/platform-engineering-template
```

## Conventions et paramètres

Voir [CONVENTIONS.md](CONVENTIONS.md) et [PARAMETERS.md](PARAMETERS.md).

> **Attention (Backstage 1.55.2)** : `publish:github` n’est pas réellement « dry-run » et peut appeler l’API GitHub lors d’un `POST /api/scaffolder/v2/tasks` avec `dryRun: true`. Pour valider uniquement le formulaire et le rendu, utiliser `gitProvider: gitlab` avec `gitlabCatalogInfoUrl`, ou un nom de dépôt existant.
