# Flux d'utilisation

Ce guide décrit le parcours complet, du formulaire Backstage jusqu'au déploiement de l'application sur K3S.

## Prérequis

- Instance Backstage opérationnelle (`http://localhost:7007`) avec le template enregistré dans `app-config.production.yaml`.
- Pour GitHub : `GITHUB_TOKEN` avec scopes `repo` et `workflow`, configuré dans `.env`.
- Pour GitLab : `GITLAB_TOKEN` (scope `api`) et `GITLAB_HOST` dans `.env` ; le module Scaffolder GitLab est activé dans le backend (`backstage-extensions/`).
- Un cluster K3S de 3 nœuds préparé par Ansible pour le déploiement final (T3 / T11).

## Étape 1 — Lancer le template depuis Backstage

1. Ouvrir `http://localhost:7007` → **Create** → **Platform Engineering (Next.js + Express)**.
2. Remplir le formulaire (voir [Paramètres et conventions](parameters.md)) :
   - `appName` : `portfolio` (kebab-case, préfixe unique de tous les artefacts) ;
   - `description` : description de l'application ;
   - `owner` : `user:development/guest` (ou `group:...`) ;
   - `gitAuthorEmail` : auteur des commits initiaux ;
   - `gitProvider` : `github` ou `gitlab`, puis `gitOwner` (et `gitlabHost`, `createGitlabGroup` si GitLab) ;
   - `ciProvider` : `github-actions`, `gitlab-ci` ou `jenkins` ;
   - `environment` : `dev`, `staging` ou `prod` ;
   - options : `domain`, `harborHost`, `imageTag`, `replicas`, `slackChannel`, `enableSlackNotifications`, `k3sClusterName`.
3. Soumettre : Backstage valide les champs (requis, regex, enums, bornes, règle conditionnelle GitLab) avant de créer la tâche.

## Étape 2 — Ce que génère le Scaffolder

| Step | Action | Effet |
| --- | --- | --- |
| `logConfig` | `debug:log` | Récapitulatif de la configuration choisie |
| `fetch` | `fetch:template` | Rend `skeleton/` avec Nunjucks (`.njk`) dans le workspace : `catalog-info.yaml`, `platform-config.yaml`, `README.md`, `mkdocs.yml`, `docs/`, et les dossiers `apps/`, `ansible/`, `charts/`, `ci/`, `gitops/`, `observability/`, `security/`, `scripts/` |
| `publishGithub` | `publish:github` | Crée le dépôt `<gitOwner>/<repoName>`, pousse la branche `main` |
| `ensureGitlabGroup` | `gitlab:group:ensureExists` | Crée le groupe GitLab si `createGitlabGroup: true` |
| `publishGitlab` | `publish:gitlab` | Crée le dépôt `<gitlabHost>/<gitOwner>/<repoName>`, pousse `main` |
| `registerGithub` / `registerGitlab` | `catalog:register` | Enregistre automatiquement `/catalog-info.yaml` (toutes les entités) dans le catalogue Backstage |

> Les entités générées sont : un `System` `<appName>`, deux `Component` `<appName>-frontend` et `<appName>-backend`, une `API` `<appName>-api` (OpenAPI 3.0), et deux `Resource` `<appName>-harbor` / `<appName>-vault`. Toutes portent `backstage.io/techdocs-ref: url:https://<gitHost>/<gitOwner>/<repoName>[/-]/tree/main`, ce qui lie `mkdocs.yml` + `docs/` à chaque fiche catalogue (GitHub et GitLab, y compris auto-hébergé) ; les deux `Component` portent aussi les annotations Kubernetes (`namespace`, `label-selector`). Les liens de sortie de la tâche pointent vers le System et les deux composants.

## Étape 3 — Vérifier la génération

```bash
# État de la tâche Scaffolder
TOKEN=$(curl -s -X POST http://localhost:7007/api/auth/guest/refresh \
  -H 'Content-Type: application/json' -d '{}' | jq -r .backstageIdentity.token)

# Entités enregistrées pour l'application
curl -s -H "Authorization: Bearer $TOKEN" \
  'http://localhost:7007/api/catalog/entities/by-query?limit=100' \
  | jq -r '.items[].metadata.name' | grep portfolio

# Documentation TechDocs publiée
curl -s -o /dev/null -w '%{http_code}\n' \
  -H "Authorization: Bearer $TOKEN" \
  'http://localhost:7007/api/techdocs/static/docs/default/template/platform-engineering-template/index.html'
```

Vérifier aussi dans l'UI :
- **Catalogue** : System, Components, API et Resources visibles avec `owner` correct ;
- **Docs** : page d'accueil TechDocs du template et de l'application générée ;
- **Dépôt Git** : présence de `platform-config.yaml`, `catalog-info.yaml`, `mkdocs.yml` et de l'arborescence complète.

## Étape 4 — Exploiter le dépôt généré (T2 → T13)

Le fichier `platform-config.yaml` est la **source de vérité unique** : il centralise namespace, noms des composants, images Harbor, chemins Vault, clés SonarQube et UID Grafana.

1. **Application** (`apps/frontend`, `apps/backend`) : Next.js + Express, Dockerfiles et configuration.
2. **Plateforme** (`ansible/`) : inventaire K3S 3 nœuds (`masters` / `workers`), `group_vars` alignés sur `platform-config.yaml`, secrets via `ansible-vault` ou `lookup('env', ...)`, rôles et playbooks (`site.yaml`, `playbooks/k3s.yaml`, `playbooks/platform.yaml`) pour installer/configurer K3S, ArgoCD, Jenkins, Harbor, Prometheus, Grafana, Vault et SonarQube.
3. **Déploiement** (`charts/` + `gitops/`) : personnaliser `values.yaml` (image, réplicas, variables d'environnement) puis laisser ArgoCD synchroniser.
4. **CI/CD & sécurité** (`ci/`, `security/`) : lint, tests unitaires, SonarQube, Snyk, Trivy, Checkov, GitGuardian, build et push vers Harbor, publication des rapports.
5. **Observabilité** (`observability/`) : Prometheus, dashboard Grafana dédié, instrumentation OpenTelemetry frontend/backend.
6. **Notifications** : Slack `<slackChannel>` pour les pipelines et les synchronisations ArgoCD.

Le détail est fourni dans la TechDocs du dépôt généré (`docs/usage.md`).

## Étape 5 — Validation finale (T12 / T13)

- Reprendre le **Portfolio** des activités précédentes, l'adapter en `Next.js + Express` et le régénérer via le template.
- Générer **GitHub Actions, GitLab CI/CD et Jenkins**, tester **au moins 2 des 3** plateformes.
- Déployer sur **K3S via ArgoCD** et vérifier Harbor, Vault, SonarQube, Prometheus, Grafana et OpenTelemetry.
- Vérifier que **tous les composants générés** figurent dans le catalogue Backstage et archiver les captures d'écran + la documentation technique.
