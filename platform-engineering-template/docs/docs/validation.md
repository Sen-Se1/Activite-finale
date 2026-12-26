# Validation et dépannage

## Contrôles automatisés

```bash
# 1. Validation statique du template et du skeleton
cd platform-engineering-template
./scripts/validate-template.sh

# 2. Configuration Docker Compose
cd ..
docker compose config --quiet

# 3. Enregistrement dans le catalogue Backstage
TOKEN=$(curl -s -X POST http://localhost:7007/api/auth/guest/refresh \
  -H 'Content-Type: application/json' -d '{}' | jq -r .backstageIdentity.token)
curl -s -H "Authorization: Bearer $TOKEN" \
  http://localhost:7007/api/catalog/entities/by-name/template/default/platform-engineering-template

# 4. Erreurs de processing du catalogue (attendu : 0)
docker exec backstage-postgres psql -U backstage -d backstage_plugin_catalog \
  -c "select entity_ref, errors from refresh_state where errors is not null and errors::text <> '[]'::text;"
```

## Tester la validation du formulaire (dry-run)

La validation du formulaire (avant exécution des steps) se teste en soumettant des valeurs invalides ou via le schéma JSON ; les actions `publish:github` et `publish:gitlab` créent réellement un dépôt :

```bash
curl -s -X POST http://localhost:7007/api/scaffolder/v2/tasks \
  -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
  -d '{
    "templateRef": "template:default/platform-engineering-template",
    "dryRun": true,
    "values": {
      "appName": "portfolio-platform",
      "description": "Portfolio microservices",
      "owner": "user:development/guest",
      "gitAuthorEmail": "dev@example.com",
      "gitProvider": "gitlab",
      "gitOwner": "Sen-Se1",
      "gitlabHost": "gitlab.com",
      "ciProvider": "gitlab-ci",
      "environment": "dev"
    }
  }'
```

> **Attention (Backstage 1.55.2)** : `publish:github` et `publish:gitlab` appellent les API externes même avec `dryRun: true`. Ne pas utiliser de nom de dépôt libre lors d'un test dry-run.

## Erreurs courantes

| Symptôme | Cause probable | Correction |
| --- | --- | --- |
| `file /app/platform-engineering-template/template.yaml does not exist` | Location lue avant la disponibilité du bind mount au démarrage | `POST /api/catalog/refresh` avec `{"entityRef":"template:default/platform-engineering-template"}` ; vérifier le montage dans `docker-compose.yml` |
| `No matching integration configuration for host ...` | `gitlabHost` absent de `integrations.gitlab` | Ajouter l'hôte dans `app-config.production.yaml` et son `GITLAB_TOKEN` dans `.env` |
| `Invalid type in config for key 'integrations.gitlab[0].token' ... got empty-string` | `GITLAB_TOKEN` vide | Laisser le fallback `not-configured` ou renseigner un PAT valide (scope `api`) |
| `The namespace ... is not found or the user doesn't have permissions` | Groupe GitLab inexistant | Cocher `createGitlabGroup` (`gitlab:group:ensureExists`) ou créer le groupe au préalable |
| `does not match pattern "^[a-z][a-z0-9-]{1,30}$"` | Majuscule, underscore ou nom trop long | Utiliser un nom kebab-case commençant par une lettre |
| `is not allowed to have the additional property ...` | `additionalProperties: false` sur un groupe de formulaire multi-étapes | Vérifier que la propriété n'a pas été réintroduite dans `template.yaml` |
| `Repository creation failed: name already exists` | Le dépôt `<gitOwner>/<repoName>` existe déjà | Choisir un autre `repoName` ou supprimer le dépôt existant |
| `Failed to initialize kubernetes backend: valid kubernetes config is missing` | Pas encore de kubeconfig K3S monté | Attendre T3/T11 (installation K3S via Ansible) |
| `Index for techdocs was not replaced: indexer received 0 documents` | Aucune doc publiée au moment du démarrage | Vérifier l'annotation `backstage.io/techdocs-ref`, déclencher `GET /api/techdocs/sync/default/template/platform-engineering-template` puis `/api/techdocs/static/docs/...` |
| `Failed to generate docs ... Docker.ping() failed ... EACCES /var/run/docker.sock` | Utilisateur `node` hors du groupe `docker` de l'hôte | `group_add: ["${DOCKER_GID:-984}"]` sur le service `backstage` |
| `PermissionError: '/output/assets'` / `EROFS: read-only file system` | Répertoire temporaire TechDocs non partagé avec l'hôte ou monté en lecture seule | `backend.workingDirectory: /tmp/opencode/techdocs` monté sur l'hôte au même chemin (writable) |
