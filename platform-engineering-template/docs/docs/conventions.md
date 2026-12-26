# Conventions de nommage (résumé)

Référence complète : fichiers `CONVENTIONS.md` et `PARAMETERS.md` à la racine du template, ainsi que la page [Paramètres et conventions](parameters.md).

| Famille | Convention | Exemple (`portfolio`, `dev`) |
| --- | --- | --- |
| System Backstage | `<appName>` | `portfolio` |
| Composants | `<appName>-frontend`, `<appName>-backend` | `portfolio-frontend` |
| Namespace K3S | `<appName>-<environment>` | `portfolio-dev` |
| Projet Harbor | `<appName>` | `portfolio` |
| Images | `<harborHost>/<appName>/<appName>-<component>:<imageTag>` | `harbor.local/portfolio/portfolio-backend:1.0.0` |
| Secrets Vault | `secret/data/platform/<appName>/<environment>/<component>` | `secret/data/platform/portfolio/dev/backend` |
| SonarQube | `<appName>-<component>` | `portfolio-frontend` |
| Dashboard Grafana | `<appName>-<environment>-overview` | `portfolio-dev-overview` |
| Applications ArgoCD | `<appName>-frontend`, `<appName>-backend` | `portfolio-backend` |
| Groupes Ansible | `masters` (1), `workers` (2), `k3s_cluster` / `k3s` | `k3s-master-1`, `k3s-worker-1..2` |
| Canal Slack | `<slackChannel>` | `#platform-notifications` |
