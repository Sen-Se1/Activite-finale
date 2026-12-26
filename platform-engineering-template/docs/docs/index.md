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
| 3.2 → 13 Artefacts restants et validation bout en bout | ⏳ |

La documentation du **dépôt généré** se trouve dans `skeleton/docs/` (`mkdocs.yml.njk`, `index.md.njk`, `architecture.md.njk`, `usage.md.njk`) et est publiée automatiquement dans TechDocs pour chaque application créée.
