# Extensions Backstage (stack locale)

L'image officielle `ghcr.io/backstage/backstage:1.55.2` ne contient pas le module
Scaffolder GitLab. Pour activer `publish:gitlab` / `gitlab:group:ensureExists`
sans reconstruire d'image, ce dossier monte :

- `backend-index.cjs.js` → `/app/packages/backend/dist/index.cjs.js` (ajoute le module GitLab)
- `node_modules/` → `/app/backstage-extensions/node_modules` (dépendances du module)

## Installation (une fois)

```bash
cd backstage-extensions
npm install --omit=dev
```

Puis redémarrer Backstage :

```bash
docker compose up -d backstage
```

> `node_modules/` est volontairement ignoré par git (volumineux, reproductible).
> Garder la version du module compatible avec la version de Backstage de `docker-compose.yml`.
