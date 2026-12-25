# Architecture cible

## Vue d'ensemble

Le template génère une **Internal Developer Platform** libre-service qui couvre tout le cycle de vie d'une application microservices Next.js / Express, du dépôt Git jusqu'à l'exploitation sur **K3S (3 nœuds)**.

```text
┌──────────────────────────────────────────────────────────────────────────────┐
│ BACKSTAGE (port 7007 + PostgreSQL 17)                                        │
│  Scaffolder  │  Catalog  │  TechDocs  │  Auth (guest dev)                     │
└───────┬──────────────────────────────────────────────────────────────────────┘
        │ formulaire : appName, gitProvider, ciProvider, environment, ...
        ▼
┌──────────────────────────────────────────────────────────────────────────────┐
│ DÉPÔT GIT GÉNÉRÉ  <gitOwner>/<repoName>  (GitHub ou GitLab, branche main)     │
│  catalog-info.yaml       platform-config.yaml       mkdocs.yml + docs/        │
│  apps/{frontend,backend} ansible/  charts/  ci/  gitops/                      │
│  observability/          security/          scripts/                          │
└───┬──────────────────────────┬──────────────────────────┬────────────────────┘
    │ (T3) Ansible             │ (T5/T6) CI/CD            │ (T11) GitOps
    ▼                          ▼                          ▼
┌───────────────┐   ┌──────────────────────────┐   ┌──────────────────────────┐
│ K3S 3 nœuds   │◀──│ GitHub Actions | GitLab  │──▶│ ArgoCD (sync auto)       │
│ + outils      │   │ CI | Jenkins             │   │ ← dépôt gitops/          │
│ plateforme    │   │ lint/test → SonarQube    │   └───────────┬──────────────┘
│  • Harbor     │   │ Snyk/Trivy/Checkov/      │               │ Helm charts
│  • Vault      │   │   GitGuardian            │               ▼
│  • SonarQube  │   │ build → push Harbor      │   ┌──────────────────────────┐
│  • Prometheus │   │ maj values GitOps        │   │ Namespace <app>-<env>    │
│  • Grafana    │   └──────────────────────────┘   │ frontend Next.js         │
│  • Jenkins    │                                  │ backend Express          │
│  • ArgoCD     │                                  │ secrets via Vault        │
└───────┬───────┘                                  └───────────┬──────────────┘
        │                                                      │
        └────────── Prometheus / Grafana / OpenTelemetry ◀──────┘
                     notifications Slack → <slackChannel>
```

## Composants applicatifs

| Composant | Technologie | Dossier | Chart Helm | Port |
| --- | --- | --- | --- | --- |
| `<appName>-frontend` | Next.js | `apps/frontend` | `charts/frontend` | 3000 |
| `<appName>-backend` | Express | `apps/backend` | `charts/backend` | 4000 |

Les deux microservices sont conteneurisés (`Dockerfile` multi-stage), publiés dans Harbor et déployés via Helm avec `values.yaml` personnalisable (image, réplicas, variables d'environnement).

## Services de plateforme

| Service | Rôle | Déploiement |
| --- | --- | --- |
| **K3S** | Cluster Kubernetes léger 3 nœuds (1 master + 2 workers) | Rôle Ansible |
| **ArgoCD** | GitOps / déploiement continu depuis `gitops/` | Rôle Ansible / Helm |
| **Harbor** | Registre Docker privé, projets créés par application | Rôle Ansible / Helm |
| **Vault** | Centralisation des secrets (KV v2), injection CI/CD et K8s | Rôle Ansible / Helm |
| **SonarQube** | Analyse de qualité et quality gate avant promotion | Rôle Ansible / Helm |
| **Jenkins** | Troisième plateforme CI/CD (Jenkinsfile généré) | Rôle Ansible / Helm |
| **Prometheus** | Métriques pods, nœuds et services applicatifs | Rôle Ansible / Helm |
| **Grafana** | Tableaux de bord (dont `<appName>-<env>-overview`) | Helm |
| **OpenTelemetry** | Traces distribuées frontend ↔ backend | Collecteur + instrumentation |

## Flux de promotion d'un artefact

```text
Commit / Merge sur main
   ↓
Lint + tests unitaires (frontend & backend)
   ↓
SonarQube (Quality Gate bloquant) + Snyk + Trivy + Checkov + GitGuardian
   ↓
Builds de production → images Docker
   ↓
Push vers Harbor  <harborHost>/<appName>/<appName>-{frontend,backend}:<imageTag>
   ↓
Mise à jour des values GitOps (image tag) dans gitops/
   ↓
ArgoCD synchronise le namespace <appName>-<environment> sur K3S
   ↓
Prometheus/Grafana (métriques) + OpenTelemetry (traces) + notification Slack
```

## Principes d'implémentation

- **Source de vérité unique** : `platform-config.yaml` dérive tous les noms de `appName` + `environment` (voir [Conventions](conventions.md)).
- **Aucun secret en clair** : Harbor, SonarQube, Vault et Slack sont centralisés dans Vault et injectés dans les pipelines.
- **Registre privé obligatoire** : Kubernetes ne consomme que des images issues de Harbor.
- **GitOps** : toute promotion passe par une modification versionnée dans `gitops/` ; ArgoCD assure la convergence continue.
- **Shift-left** : la qualité et la sécurité bloquent la promotion avant le déploiement.
- **Standardisation multi-CI** : mêmes étapes sur GitHub Actions, GitLab CI/CD et Jenkins.
