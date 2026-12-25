# Architecture cible

```text
Backstage (Scaffolder + Catalog + TechDocs)
        │  formulaire : appName, gitProvider, ciProvider, environment, ...
        ▼
Dépôt GitHub / GitLab généré
  ├── apps/frontend (Next.js) + apps/backend (Express) + Dockerfiles
  ├── ansible/      → K3S (3 nœuds), ArgoCD, Jenkins, Harbor, Prometheus,
  │                    Grafana, Vault, SonarQube
  ├── charts/       → Helm frontend & backend (values personnalisables)
  ├── ci/           → GitHub Actions, GitLab CI/CD, Jenkinsfile
  ├── gitops/       → Applications ArgoCD + values par environnement
  ├── observability/→ Prometheus, Grafana, OpenTelemetry
  ├── security/     → Snyk, Trivy, Checkov, GitGuardian
  ├── docs/         → TechDocs (mkdocs)
  └── platform-config.yaml (conventions calculées)
        │
        ▼
CI/CD → lint/test → SonarQube → Snyk/Trivy/Checkov/GitGuardian
      → build Docker → Harbor → mise à jour GitOps
        │
        ▼
ArgoCD → K3S (namespace <appName>-<environment>)
          ├─ pods frontend/backend (images Harbor)
          ├─ secrets vault
          └─ métriques Prometheus/Grafana + traces OpenTelemetry
        │
        ▼
Notifications Slack
```

## Principes

- **Une seule source de vérité** : `platform-config.yaml` dérive tous les noms de `appName` + `environment`.
- **Aucun secret en clair** : les identifiants sont centralisés dans Vault et injectés dans les pipelines.
- **Images privées** : Harbor est la seule source d'images pour Kubernetes.
- **GitOps** : ArgoCD synchronise en continu les environnements depuis `gitops/`.
- **Quality gate** : la promotion des artefacts est conditionnée aux analyses SonarQube et aux scans de sécurité.
