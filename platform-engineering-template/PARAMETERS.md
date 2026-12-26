# Paramètres communs — Formulaire Backstage

Ces paramètres constituent le socle du formulaire `spec.parameters` de `template.yaml` (finalisation complète en **1.2**). Ils alimentent `skeleton/platform-config.yaml.njk`, puis l’ensemble des artefacts générés (Ansible, Helm, CI/CD, GitOps, observabilité).

| Paramètre | Type | Obligatoire | Défaut | Validation / valeurs | Usage |
| --- | --- | --- | --- | --- | --- |
| `appName` | string | ✅ | — | `^[a-z][a-z0-9-]{1,30}$`, 2–31 car. | Nom du System, préfixe de tous les composants |
| `description` | string | ✅ | — | 3–300 car. | Description du projet et du dépôt |
| `owner` | string | ✅ | `user:development/guest` | `^(user\|group):[a-z0-9_-]+/[a-z0-9_-]+$` | `spec.owner` Backstage des entités générées |
| `gitAuthorName` | string | ❌ | `${gitOwner}` | ≤ 100 car. | Auteur des commits initiaux |
| `gitAuthorEmail` | string | ✅ | — | `^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$` | Email de l’auteur des commits initiaux |
| `gitProvider` | string | ✅ | `github` | `github` \| `gitlab` | Création du dépôt + intégrations + URL GitOps |
| `gitOwner` | string | ✅ | — | `^[a-zA-Z0-9._-]+$`, 1–100 car. | Utilisateur/organisation GitHub ou groupe GitLab |
| `repoName` | string | ❌ | `${appName}` | `^[a-z][a-z0-9-]{1,30}$` | Nom du dépôt généré (surcharge possible) |
| `repoVisibility` | string | ❌ | `private` | `public` \| `private` | Visibilité du dépôt créé |
| `gitlabHost` | string | ❌ | `gitlab.com` | hostname ou `host:port` | Hôte GitLab pour `publish:gitlab` et le lien dépôt |
| `createGitlabGroup` | boolean | ❌ | `false` | `true` \| `false` | Crée le groupe GitLab via `gitlab:group:ensureExists` avant le dépôt |
| `ciProvider` | string | ✅ | `github-actions` | `github-actions` \| `gitlab-ci` \| `jenkins` | Plateforme CI/CD principale ; les 3 pipelines sont générés (validation PDF) |
| `environment` | string | ✅ | `dev` | `dev` \| `staging` \| `prod` | Namespace, valeurs Helm, chemins Vault, dashboard |
| `domain` | string | ❌ | `localhost` | hostname (≤ 63 car.) | Ingress `<appName>.<domain>` |
| `harborHost` | string | ❌ | `harbor.local` | hostname ou `host:port` | Registre privé des images Docker |
| `imageTag` | string | ❌ | `1.0.0` | `^[0-9]+\.[0-9]+\.[0-9]+$` | Tag initial des images publiées dans Harbor |
| `replicas` | integer | ❌ | `1` | `1..10` | Nombre de réplicas par défaut (personnalisable dans `values.yaml`) |
| `slackChannel` | string | ❌ | `#platform-notifications` | `^#[a-z0-9_-]+$` | Notifications CI/CD et ArgoCD |
| `enableSlackNotifications` | boolean | ❌ | `true` | `true` \| `false` | Activation des notifications Slack |
| `k3sClusterName` | string | ❌ | `k3s-platform` | `^[a-z0-9-]+$` | Identifiant du cluster K3S 3 nœuds (Ansible) |

## Règles de validation du formulaire

- Chaque groupe `spec.parameters` déclare `type: object` avec ses propres `required` ; `additionalProperties: false` est volontairement omis car Backstage valide l’objet `values` plat contre chaque groupe du formulaire.
- `required` impose les options obligatoires par étape du formulaire.
- `pattern` valide les noms (kebab-case), références d’entités Backstage, emails, hostnames/URLs, tags SemVer et canaux Slack.
- `enum` + bornes `minLength`/`maxLength`/`minimum`/`maximum` contraignent les choix et valeurs numériques.
- Les étapes `publish:github` / `publish:gitlab`, `ensureGitlabGroup` et `registerGithub` / `registerGitlab` sont sélectionnées par `if` selon `gitProvider` et `createGitlabGroup`.

## Variables dérivées (calculées, non saisies)

| Variable dérivée | Formule |
| --- | --- |
| `namespace` | `<appName>-<environment>` |
| `frontendComponent` | `<appName>-frontend` |
| `backendComponent` | `<appName>-backend` |
| `harborProject` | `<appName>` |
| `frontendImage` | `<harborHost>/<appName>/<appName>-frontend:<imageTag>` |
| `backendImage` | `<harborHost>/<appName>/<appName>-backend:<imageTag>` |
| `vaultPathPrefix` | `secret/data/platform/<appName>/<environment>` |
| `sonarProjectPrefix` | `<appName>` |
| `grafanaDashboardUid` | `<appName>-<environment>-overview` |
| `gitRepoUrl` | `<gitProvider>:<gitOwner>/<repoName>` |
| `argocdAppPrefix` | `<appName>` |

## Variables d’environnement / secrets attendus côté Backstage (hors formulaire)

| Variable | Rôle |
| --- | --- |
| `GITHUB_TOKEN` | Création de dépôt, push, dispatch GitHub Actions (scopes `repo`, `workflow`) |
| `GITLAB_TOKEN` | Création de groupe/dépôt, push et pipelines GitLab CI/CD (scope `api`) |
| `GITLAB_HOST` | Hôte GitLab de l'intégration (`gitlab.com` par défaut) |
| `BACKSTAGE_BASE_URL` | URL de l’instance Backstage pour les liens catalogue |

> Les identifiants Harbor, Vault, SonarQube et Slack ne sont **pas** saisis dans le formulaire : ils sont centralisés dans Vault et injectés dans les pipelines CI/CD.
