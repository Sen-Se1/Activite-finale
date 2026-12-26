# Paramètres et validation du formulaire

Référence complète : fichier `PARAMETERS.md` à la racine du template (voir aussi [Conventions de nommage](conventions.md)).

## Groupes du formulaire

### 1. Informations de l'application
| Paramètre | Obligatoire | Défaut | Validation |
| --- | --- | --- | --- |
| `appName` | ✅ | — | `^[a-z][a-z0-9-]{1,30}$`, 2–31 car. |
| `description` | ✅ | — | 3–300 car. |
| `owner` | ✅ | `user:development/guest` | `^(user\|group):[a-z0-9_-]+/[a-z0-9_-]+$` |
| `gitAuthorName` | ❌ | `gitOwner` | ≤ 100 car. |
| `gitAuthorEmail` | ✅ | — | expression régulière email |

### 2. Dépôt Git, CI/CD et environnement
| Paramètre | Obligatoire | Défaut | Validation |
| --- | --- | --- | --- |
| `gitProvider` | ✅ | `github` | `github` \| `gitlab` |
| `gitOwner` | ✅ | — | `^[a-zA-Z0-9._-]+$`, 1–100 car. |
| `repoName` | ❌ | `appName` | `^[a-z][a-z0-9-]{1,30}$` |
| `repoVisibility` | ❌ | `private` | `private` \| `public` |
| `gitlabHost` | ❌ | `gitlab.com` | hostname ou `host:port` |
| `createGitlabGroup` | ❌ | `false` | booléen |
| `ciProvider` | ✅ | `github-actions` | `github-actions` \| `gitlab-ci` \| `jenkins` |
| `environment` | ✅ | `dev` | `dev` \| `staging` \| `prod` |

### 3. Plateforme et options de déploiement
| Paramètre | Obligatoire | Défaut | Validation |
| --- | --- | --- | --- |
| `domain` | ❌ | `localhost` | hostname ≤ 63 car. |
| `harborHost` | ❌ | `harbor.local` | hostname ou `host:port` |
| `imageTag` | ❌ | `1.0.0` | `^[0-9]+\.[0-9]+\.[0-9]+$` |
| `replicas` | ❌ | `1` | entier `1..10` |
| `slackChannel` | ❌ | `#platform-notifications` | `^#[a-z0-9_-]+$` |
| `enableSlackNotifications` | ❌ | `true` | booléen |
| `k3sClusterName` | ❌ | `k3s-platform` | `^[a-z0-9-]+$` |

## Règles de validation appliquées

- `required` par groupe : options obligatoires vérifiées avant le lancement de la tâche.
- `pattern`, `enum`, `minLength`, `maxLength`, `minimum`, `maximum` : contrôle des noms, emails, URLs, hostnames, tags de version, canaux et bornes.
- Conditions `if` sur les steps : `publish:github` / `registerGithub` si `gitProvider == github`, `publish:gitlab` / `registerGitlab` si `gitProvider == gitlab`, `gitlab:group:ensureExists` si `createGitlabGroup == true`.
- `additionalProperties: false` est volontairement omis : Backstage valide l'objet `values` plat contre chaque groupe du formulaire.

## Variables dérivées

| Variable | Formule |
| --- | --- |
| `namespace` | `<appName>-<environment>` |
| `frontend` / `backend` | `<appName>-frontend` / `<appName>-backend` |
| `harborProject` | `<appName>` |
| `frontendImage` | `<harborHost>/<appName>/<appName>-frontend:<imageTag>` |
| `backendImage` | `<harborHost>/<appName>/<appName>-backend:<imageTag>` |
| `vaultPathPrefix` | `secret/data/platform/<appName>/<environment>` |
| `grafanaDashboardUid` | `<appName>-<environment>-overview` |

Ces valeurs sont matérialisées dans `platform-config.yaml` du dépôt généré.

## Secrets côté Backstage (hors formulaire)

| Variable | Usage |
| --- | --- |
| `GITHUB_TOKEN` | Création de dépôt, push, dispatch GitHub Actions (`repo`, `workflow`) |
| `GITLAB_TOKEN` | Création de groupe/dépôt, push, GitLab CI (`api`) |
| `GITLAB_HOST` | Hôte GitLab de l'intégration (`gitlab.com` par défaut) |

Les identifiants Harbor, Vault, SonarQube et Slack ne sont jamais saisis dans le formulaire : ils sont centralisés dans Vault.
