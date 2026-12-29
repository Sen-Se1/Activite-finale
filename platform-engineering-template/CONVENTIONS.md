# Conventions de nommage — Template Platform Engineering

Source de vérité unique pour les noms générés : `skeleton/platform-config.yaml.njk`.
Toutes les valeurs sont dérivées de `appName` et `environment` afin de garantir un nommage déterministe, reproductible et compatible Backstage / Kubernetes / Harbor / Vault / ArgoCD / SonarQube.

## 1. Règles générales

| Élément | Règle | Exemple (`appName=portfolio`, `environment=dev`) |
| --- | --- | --- |
| `appName` | `^[a-z][a-z0-9-]{1,30}$`, kebab-case, commence par une lettre | `portfolio` |
| `environment` | `dev` \| `staging` \| `prod` | `dev` |
| `imageTag` | `^[0-9]+\.[0-9]+\.[0-9]+$` (semver) ou `sha-<7>` | `1.0.0` |
| Séparateur | `-` uniquement (jamais `_` ni majuscules dans les noms d’entités/ressources) | — |
| Longueur max | 63 caractères (limite DNS label / Kubernetes) | — |

## 2. Entités Backstage (`catalog-info.yaml`)

| Entité | Convention | Exemple |
| --- | --- | --- |
| System | `<appName>` | `portfolio` |
| Component frontend | `<appName>-frontend` | `portfolio-frontend` |
| Component backend | `<appName>-backend` | `portfolio-backend` |
| API | `<appName>-api` | `portfolio-api` |
| Resource (registre) | `<appName>-harbor` | `portfolio-harbor` |
| Resource (secrets) | `<appName>-vault` | `portfolio-vault` |
| Location (GitOps) | `<appName>-gitops` | `portfolio-gitops` |

- `spec.owner` : valeur du paramètre `owner` (par défaut `user:development/guest` pour correspondre à l’identité guest active).
- `annotations.backstage.io/techdocs-ref` : `url:https://<gitHost>/<gitOwner>/<repoName>/tree/main` (ou `/-/tree/main` pour GitLab) sur **toutes** les entités. Une référence `url:` absolue est utilisée car `dir:.` serait résolu relativement à `backstage.io/source-location` (qui pointe vers `apps/frontend` ou `apps/backend` pour les composants) et ne trouverait pas `mkdocs.yml` à la racine.
- `annotations.backstage.io/source-location` : `url:https://<gitHost>/<gitOwner>/<repoName>` (ou `/tree/main/apps/<component>`), avec `gitHost` dérivé de `gitProvider` (`github.com` ou `gitlabHost`).
- `annotations.backstage.io/kubernetes-namespace` et `backstage.io/kubernetes-label-selector` sur les deux `Component` pour les relier aux workloads K3S du namespace `<appName>-<environment>`.
- Enregistrement automatique : `catalog:register` (`/catalog-info.yaml`) après `publish:github` ou `publish:gitlab`.

## 3. Dépôt Git et branches

| Élément | Convention | Exemple |
| --- | --- | --- |
| Dépôt | `<gitOwner>/<repoName>` (`repoName` = `appName` par défaut) | `Sen-Se1/portfolio` |
| Branche par défaut | `main` | `main` |
| Branche GitOps | `main` (même dépôt, dossier `gitops/`) | `gitops/environments/dev/values.yaml` |

## 4. Kubernetes / Helm / ArgoCD

| Élément | Convention | Exemple |
| --- | --- | --- |
| Namespace | `<appName>-<environment>` | `portfolio-dev` |
| Chart frontend | `charts/frontend` → release `<appName>-frontend` | `portfolio-frontend` |
| Chart backend | `charts/backend` → release `<appName>-backend` | `portfolio-backend` |
| Service Kubernetes | `<appName>-frontend`, `<appName>-backend` | `portfolio-backend` |
| ConfigMap | `<appName>-frontend-config`, `<appName>-backend-config` | `portfolio-backend-config` |
| Secret (référence Vault) | `<appName>-<component>-secret` | `portfolio-backend-secret` |
| Application ArgoCD | `<appName>-frontend`, `<appName>-backend` (namespace `argocd`) | `portfolio-frontend` |
| Ingress host | `<appName>.<domain>` (ex. `portfolio.localhost`) | `portfolio.localhost` |
| Env values | `gitops/environments/<environment>/values-<component>.yaml` | `.../dev/values-frontend.yaml` |

Labels Kubernetes standards sur toutes les ressources :
```yaml
app.kubernetes.io/name: <appName>-<component>
app.kubernetes.io/component: <frontend|backend>
app.kubernetes.io/part-of: <appName>
app.kubernetes.io/environment: <environment>
app.kubernetes.io/managed-by: argocd
```

## 5. Images Docker & Harbor

| Élément | Convention | Exemple |
| --- | --- | --- |
| Projet Harbor | `<appName>` (créé automatiquement) | `portfolio` |
| Image frontend | `<harborHost>/<appName>/<appName>-frontend:<imageTag>` | `harbor.local/portfolio/portfolio-frontend:1.0.0` |
| Image backend | `<harborHost>/<appName>/<appName>-backend:<imageTag>` | `harbor.local/portfolio/portfolio-backend:1.0.0` |
| Compte robot Harbor | `robot$<appName>+ci` (compte robot projet Harbor, droits push/pull sur `<appName>` uniquement) | `robot$portfolio+ci` |
| Dockerfile | `apps/frontend/Dockerfile`, `apps/backend/Dockerfile` | — |

Règle : Kubernetes **ne tire jamais** d’image depuis Docker Hub ; toutes les images proviennent de Harbor (via `values.yaml`).

## 6. Secrets & Vault

| Élément | Convention | Exemple |
| --- | --- | --- |
| Montage KV v2 | `secret/data/platform/<appName>/<environment>/<component>` | `secret/data/platform/portfolio/dev/backend` |
| Politique Vault | `<appName>-<environment>-policy` | `portfolio-dev-policy` |
| Rôle Kubernetes auth | `<appName>-<environment>` | `portfolio-dev` |
| Clés typiques | `HARBOR_USERNAME`, `HARBOR_PASSWORD`, `SONAR_TOKEN`, `SLACK_WEBHOOK_URL`, `DATABASE_URL` | — |

## 7. Qualité, sécurité et observabilité

| Élément | Convention | Exemple |
| --- | --- | --- |
| SonarQube project key | `<appName>-<component>` | `portfolio-frontend` |
| Grafana dashboard UID | `<appName>-<environment>-overview` (≤ 40 car.) | `portfolio-dev-overview` |
| Datasource Grafana | `Prometheus` (provisionnée automatiquement) | — |
| ServiceMonitor Prometheus | `<appName>-<component>` | `portfolio-backend` |
| Collecteur OTel | `otel-collector` (namespace `observability`) | — |
| Service OTel | `otel-collector:4317` (gRPC) / `4318` (HTTP) | — |
| Canal Slack | `<slackChannel>` (défaut `#platform-notifications`) | `#platform-notifications` |

## 8. Fichiers de configuration du dépôt généré

```text
<repoName>/
├── catalog-info.yaml          # Backstage (System + Components + Resource)
├── platform-config.yaml       # Valeurs calculées (T1.1), consommées par Ansible/Helm/CI
├── mkdocs.yml + docs/         # TechDocs
├── apps/{frontend,backend}/
├── ansible/
│   ├── ansible.cfg + requirements.yml + site.yaml
│   ├── inventories/hosts.ini      # K3S 3 nœuds : [masters], [workers], [k3s_cluster]
│   ├── group_vars/                # all, k3s_cluster, masters, workers, secrets.yaml.example
│   ├── host_vars/                 # surcharges par nœud
│   ├── playbooks/  templates/  roles/{common,k3s,argocd,jenkins,harbor,prometheus,grafana,vault,sonarqube}
├── charts/{frontend,backend}/
├── ci/{github,gitlab,jenkins}/
├── gitops/{apps,environments}/
├── observability/{prometheus,grafana,opentelemetry}/
├── security/
└── scripts/
```

## 8bis. Ansible (T3.1)

| Élément | Convention |
| --- | --- |
| Groupes inventaire | `masters` (1 nœud), `workers` (2 nœuds), `k3s_cluster` (alias `k3s`) |
| Nœuds | `k3s-master-1` (`192.168.56.10`), `k3s-worker-1` (`192.168.56.11`), `k3s-worker-2` (`192.168.56.12`) |
| Variables | Préfixe par domaine (`app_*`, `k3s_*`, `harbor_*`, `vault_*`, `argocd_*`, ...) ; `group_vars/all.yaml` aligné sur `platform-config.yaml` |
| Priorité | `host_vars` > `group_vars/<groupe>` > `group_vars/all` > `roles/<rôle>/defaults` |
| Secrets | `group_vars/secrets.yaml` chiffré via `ansible-vault` (modèle `secrets.yaml.example`) ou `lookup('env', '<VAR>')` ; jamais de secret en clair |
| Fichiers locaux ignorés | `ansible/.vault_pass`, `ansible/group_vars/secrets.yaml`, `ansible/inventories/hosts.local.ini` |

## 9. Règles de validation

- Un nom ne doit jamais contenir de majuscule, d’underscore ou d’espace dans les identifiants Kubernetes/Backstage/Harbor.
- `appName` + `environment` + `-overview` doit rester ≤ 40 caractères (UID Grafana) ; si dépassement, tronquer `appName` côté UID uniquement.
- Tous les chemins de montage utilisent des **chemins relatifs** au dépôt généré (jamais de chemin absolu machine).
- Les secrets ne sont **jamais** stockés en clair dans `platform-config.yaml` ni dans `values.yaml` : uniquement des références Vault (`vault:` / `secretKeyRef`).
