# Paramètres communs — Formulaire Backstage

Ces paramètres constituent le socle du formulaire `spec.parameters` de `template.yaml` (finalisation complète en **1.2**). Ils alimentent `skeleton/platform-config.yaml.njk`, puis l’ensemble des artefacts générés (Ansible, Helm, CI/CD, GitOps, observabilité).

| Paramètre | Type | Obligatoire | Défaut | Validation / valeurs | Usage |
| --- | --- | --- | --- | --- | --- |
| `appName` | string | ✅ | — | `^[a-z][a-z0-9-]{1,30}$` | Nom du System, préfixe de tous les composants |
| `description` | string | ✅ | — | non vide | Description du projet et du dépôt |
| `owner` | string | ✅ | `user:development/guest` | `^(user\|group):[a-z0-9_-]+/[a-z0-9_-]+$` | `spec.owner` Backstage des entités générées |
| `gitProvider` | string | ✅ | `github` | `github` \| `gitlab` | Création du dépôt + intégrations + URL GitOps |
| `gitOwner` | string | ✅ | — | `^[a-zA-Z0-9._-]+$` | Utilisateur/organisation GitHub ou groupe GitLab |
| `repoName` | string | ❌ | `${appName}` | `^[a-z][a-z0-9-]{1,30}$` | Nom du dépôt généré (surcharge possible) |
| `repoVisibility` | string | ❌ | `private` | `public` \| `private` | Visibilité du dépôt créé |
| `ciProvider` | string | ✅ | `github-actions` | `github-actions` \| `gitlab-ci` \| `jenkins` | Plateforme CI/CD principale ; les 3 pipelines sont générés (validation PDF) |
| `environment` | string | ✅ | `dev` | `dev` \| `staging` \| `prod` | Namespace, valeurs Helm, chemins Vault, dashboard |
| `domain` | string | ❌ | `localhost` | hostname valide | Ingress `<appName>.<domain>` |
| `harborHost` | string | ❌ | `harbor.local` | hostname/IP:port | Registre privé des images Docker |
| `imageTag` | string | ❌ | `1.0.0` | `^[0-9]+\.[0-9]+\.[0-9]+$` | Tag initial des images publiées dans Harbor |
| `replicas` | integer | ❌ | `1` | `1..10` | Nombre de réplicas par défaut (personnalisable dans `values.yaml`) |
| `slackChannel` | string | ❌ | `#platform-notifications` | `^#[a-z0-9_-]+$` | Notifications CI/CD et ArgoCD |
| `k3sClusterName` | string | ❌ | `k3s-platform` | `^[a-z0-9-]+$` | Identifiant ducluster K3S 3 nœuds (Ansible) |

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
| `GITLAB_TOKEN` | Création de dépôt et pipelines GitLab CI/CD (scope `api`) |
| `BACKSTAGE_BASE_URL` | URL de l’instance Backstage pour les liens catalogue |

> Les identifiants Harbor, Vault, SonarQube et Slack ne sont **pas** saisis dans le formulaire : ils sont centralisés dans Vault et injectés dans les pipelines CI/CD.
