# Template Platform Engineering

Template Scaffolder Backstage pour générer une **Internal Developer Platform** complète autour d'une application microservices **Next.js + Express** sur **K3S**.

## Objectif

Fournir aux équipes un parcours libre-service automatisant :

1. la création du dépôt (**GitHub** ou **GitLab**) et de la structure applicative ;
2. l'enregistrement des composants dans le **catalogue Backstage** et la génération **TechDocs** ;
3. l'installation/configuration de la plateforme via **Ansible** (K3S 3 nœuds, ArgoCD, Jenkins, Harbor, Prometheus, Grafana, Vault, SonarQube) ;
4. le déploiement **Helm** et le **GitOps ArgoCD** ;
5. les pipelines **GitHub Actions / GitLab CI / Jenkins** avec qualité, sécurité, build et publication vers **Harbor** ;
6. l'observabilité (**Prometheus**, **Grafana**, **OpenTelemetry**), les secrets (**Vault**) et les notifications **Slack**.

## Structure du template

| Chemin | Rôle |
| --- | --- |
| `template.yaml` | Descripteur Scaffolder (paramètres, steps, outputs) |
| `CONVENTIONS.md` | Conventions de nommage de tous les artefacts générés |
| `PARAMETERS.md` | Paramètres communs du formulaire et variables dérivées |
| `skeleton/` | Arborescence générée dans le dépôt applicatif |
| `docs/` | TechDocs du template |
| `scripts/validate-template.sh` | Validation statique du template et du skeleton |

## État

- **1.1** : structure, conventions, paramètres communs ✅
- **1.2** : formulaire complet et étapes de génération ⏳
- **1.3** : documentation technique finale ⏳
