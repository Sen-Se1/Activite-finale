# Template Platform Engineering

Template Scaffolder Backstage pour générer une **Internal Developer Platform (IDP)** complète autour d'une application microservices **Next.js (frontend) + Express (backend)**, déployée sur un cluster **K3S de 3 nœuds** via **ArgoCD**.

## Objectif

Offrir aux équipes de développement un parcours **libre-service** qui automatise :

1. la création du dépôt **GitHub** ou **GitLab** et la structure applicative ;
2. l'enregistrement des composants dans le **catalogue Backstage** et la génération **TechDocs** ;
3. l'installation et la configuration de la plateforme avec **Ansible** (K3S, ArgoCD, Jenkins, Harbor, Prometheus, Grafana, Vault, SonarQube) ;
4. le packaging **Helm** et le déploiement **GitOps ArgoCD** ;
5. les pipelines **GitHub Actions / GitLab CI / Jenkins** (qualité, sécurité, build, publication) ;
6. l'observabilité (**Prometheus**, **Grafana**, **OpenTelemetry**), les secrets (**Vault**) et les notifications **Slack**.

## Documentation

| Page | Contenu |
| --- | --- |
| [Architecture cible](architecture.md) | Composants de la plateforme et flux de bout en bout |
| [Flux d'utilisation](usage.md) | Procédure pas à pas depuis le formulaire Backstage jusqu'au déploiement |
| [Paramètres et conventions](parameters.md) | Champs du formulaire, validation et variables dérivées |
| [Conventions de nommage](conventions.md) | Règles de nommage de tous les artefacts générés |
| [Validation et dépannage](validation.md) | Contrôles automatiques, dry-run et erreurs courantes |

## État d'avancement

| Tâche | Statut |
| --- | --- |
| 1.1 Structure, conventions, paramètres communs | ✅ |
| 1.2 `template.yaml` (formulaire, validation, steps, outputs) | ✅ |
| 1.3 Documentation TechDocs du template et du projet généré | ✅ |
| 2.1 Création automatique du dépôt GitHub/GitLab, tokens et permissions | ✅ |
| 2.2 Structure applicative Next.js + Express | ✅ |
| 2.3 Conteneurisation (Dockerfiles, `.dockerignore`) | ✅ |
| 2.4 Catalogue Backstage et liaison TechDocs | ✅ |
| 3.1 Structure Ansible (inventaire K3S 3 nœuds, variables/secrets) | ✅ |
| 3.2 Rôles Ansible de base, handlers et templates Jinja2 | ✅ |
| 3.3 Rôle K3S (cluster 3 nœuds : master, workers, vérification `kubectl`) | ✅ |
| 3.4 Rôles outils plateforme (ArgoCD, Jenkins, Harbor, Prometheus, Grafana, Vault, SonarQube) | ✅ |
| 3.5 Orchestration (`site.yaml`, playbooks modulaires, tags, documentation) | ✅ |
| 4.1 → 4.3 Charts Helm frontend/backend et valeurs par environnement (`dev`, `staging`, `prod`) | ✅ |
| 5.1 → 5.5 Pipelines CI/CD (GitHub Actions, GitLab CI, Jenkins) et standardisation | ✅ |
| 6.1 → 6.3 Qualité de base, scans sécurité (Snyk, Trivy, Checkov, GitGuardian) et gates | ✅ |
| 7.1 → 7.3 Harbor (déploiement, projets/robots API, intégration CI/Helm) | ✅ |
| 8.1 → 8.3 Vault (déploiement, KV v2, auth Kubernetes, documentation) | ✅ |
| 9.1 → 9.2 SonarQube (déploiement, projets/tokens API, Quality Gate) | ✅ |
| 10.1 → 10.4 Observabilité (Prometheus `/metrics`, Grafana, OpenTelemetry Collector) | ✅ |
| 11.1 → 11.4 GitOps ArgoCD (Applications, auto-sync, K3S, notifications Slack) | ✅ |
| 12 → 13 Validation bout en bout (portfolio + infra live) et packaging final | ⏳ |

La documentation du **dépôt généré** se trouve dans `skeleton/docs/` (`mkdocs.yml.njk`, `index.md.njk`, `architecture.md.njk`, `usage.md.njk`, `security.md.njk`, `observability-gitops.md.njk`) et est publiée automatiquement dans TechDocs pour chaque application créée.
