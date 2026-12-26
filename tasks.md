## Projet (d’après le PDF)

Créer un **template Backstage “Platform Engineering”** qui génère automatiquement une plateforme libre-service pour une application microservices **Next.js (frontend) + Express (backend)**, couvrant : scaffolding, GitHub/GitLab, Docker, Ansible, K3S, Helm, CI/CD, sécurité, Harbor, Vault, SonarQube, observabilité (Prometheus/Grafana/OpenTelemetry), GitOps (ArgoCD) et notifications Slack.

*Note : la stack Backstage Docker est opérationnelle (`localhost:7007`), le catalogue et la TechDocs du template `platform-engineering-template` sont publiés (T1.1 → T1.3 terminées).*

---

## Tâches et sous-tâches

### 1) Cadrage et initialisation du template Backstage
- [x] **1.1 Définir la structure du repository du template**
  - [x] Créer l’arborescence du template Backstage (skeleton, `template.yaml`, docs, scripts).
  - [x] Définir les conventions de nommage (app, composants, namespaces, images, projets Harbor).
  - [x] Définir les variables/paramètres communs (nom app, owner, repo, environnement, domaine, etc.).
- [x] **1.2 Créer le template Backstage “Platform Engineering”**
  - [x] Rédiger `template.yaml` (metadata, paramètres, steps, outputs).
  - [x] Ajouter les paramètres de formulaire nécessaires (provider Git, CI/CD, nom, description, owner, options déploiement).
  - [x] Ajouter la validation des entrées (noms, URLs, options obligatoires).
- [x] **1.3 Préparer la documentation du template**
  - [x] Créer la structure TechDocs du template/projet (`mkdocs.yml`, `docs/`).
  - [x] Documenter l’architecture cible et le flux d’utilisation.

### 2) Génération de l’application (microservices Next.js / Express)
- [x] **2.1 Paramétrer le choix du fournisseur Git**
  - [x] Ajouter le choix `GitHub` ou `GitLab` dans le formulaire Backstage.
  - [x] Configurer l’action de création automatique du dépôt selon le choix.
  - [x] Configurer les permissions/variables nécessaires (tokens, org/group, visibilité).
- [x] **2.2 Générer la structure applicative**
  - [x] Générer le microservice `frontend` Next.js (structure de base, scripts, config).
  - [x] Générer le microservice `backend` Express (structure de base, routes santé, scripts, config).
  - [x] Ajouter la configuration commune (README, `.env.example`, lint/test scripts, etc.).
- [x] **2.3 Conteneurisation**
  - [x] Créer le `Dockerfile` frontend (build/production).
  - [x] Créer le `Dockerfile` backend (build/production).
  - [x] Ajouter `.dockerignore` et bonnes pratiques (image légère, non-root si possible).
- [x] **2.4 Intégration catalogue Backstage**
  - [x] Générer les descripteurs `catalog-info.yaml` (System/Component/Resource/API selon besoin).
  - [x] Enregistrer automatiquement les composants frontend/backend dans le catalogue.
  - [x] Lier la documentation TechDocs aux entités du catalogue.

### 3) Automatisation plateforme avec Ansible
- [x] **3.1 Créer la structure Ansible (bonnes pratiques)**
  - [x] Générer l’arborescence (`inventories/`, `roles/`, `playbooks/`, `group_vars/`, `templates/`).
  - [x] Créer les inventaires pour cluster K3S (3 nœuds) et groupes (masters/workers).
  - [x] Définir les conventions de variables et secrets Ansible.
- [x] **3.2 Implémenter les rôles Ansible de base**
  - [x] Créer les rôles avec `tasks/`, `handlers/`, `defaults/vars/`, `templates/`, `meta/` si besoin.
  - [x] Implémenter les handlers (restart/reload services, apply manifests, etc.).
  - [x] Créer les templates Jinja2 pour configurations des outils.
- [x] **3.3 Rôle K3S (cluster 3 nœuds)**
  - [x] Automatiser installation/configuration du nœud master.
  - [x] Automatiser jointure des workers.
  - [x] Vérifier état du cluster et accès `kubectl`.
- [x] **3.4 Rôles outils plateforme**
  - [x] Automatiser installation/configuration d’**ArgoCD**.
  - [x] Automatiser installation/configuration de **Jenkins**.
  - [x] Automatiser installation/configuration d’**Harbor**.
  - [x] Automatiser installation/configuration de **Prometheus**.
  - [x] Automatiser installation/configuration de **Grafana**.
  - [x] Automatiser installation/configuration de **Vault**.
  - [x] Automatiser installation/configuration de **SonarQube**.
- [x] **3.5 Orchestration**
  - [x] Créer playbook(s) principal(aux) pour déployer la plateforme complète.
  - [x] Ajouter tags Ansible pour exécution ciblée par composant.
  - [x] Documenter prérequis et commandes d’exécution.

### 4) Déploiement Kubernetes avec Helm
- [x] **4.1 Chart Helm frontend**
  - [x] Créer le chart (Deployment, Service, Ingress/HTTPRoute si prévu, ConfigMap/Secret refs).
  - [x] Ajouter `values.yaml` paramétrable (image, tag, replicas, env, resources, ingress).
  - [x] Ajouter probes/resources/labels standards.
- [x] **4.2 Chart Helm backend**
  - [x] Créer le chart (Deployment, Service, ConfigMap/Secret refs).
  - [x] Ajouter `values.yaml` paramétrable (image, tag, replicas, env, resources, port).
  - [x] Exposer endpoint de santé pour supervision.
- [x] **4.3 Compatibilité ArgoCD / GitOps**
  - [x] S’assurer que les charts sont déployables par ArgoCD (valeurs, chemins, versions).
  - [x] Prévoir valeurs par environnement (ex. `values-dev.yaml`) si nécessaire.
  - [x] Vérifier la personnalisation image/réplicas/variables d’environnement.

### 5) Pipelines CI/CD (GitHub Actions, GitLab CI, Jenkins)
- [x] **5.1 Paramètre de sélection CI/CD dans Backstage**
  - [x] Ajouter le choix de plateforme CI/CD dans le formulaire.
  - [x] Générer les fichiers pipeline selon la sélection (ou générer les 3, selon stratégie retenue).
- [x] **5.2 Pipeline GitHub Actions**
  - [x] Créer workflow(s) CI/CD (lint, test, build, scan, image, push, deploy trigger).
  - [x] Configurer secrets/variables (Harbor, SonarQube, Vault, Slack, cluster/GitOps).
  - [x] Publier artefacts/rapports.
- [x] **5.3 Pipeline GitLab CI/CD**
  - [x] Créer `.gitlab-ci.yml` avec stages standardisés.
  - [x] Configurer variables/protected secrets et intégrations.
  - [x] Publier artefacts/rapports.
- [x] **5.4 Jenkinsfile**
  - [x] Créer `Jenkinsfile` déclaratif avec stages équivalents.
  - [x] Configurer credentials Jenkins (registry, Sonar, Vault, Slack, Git).
  - [x] Publier artefacts/rapports.
- [x] **5.5 Standardisation et connexions**
  - [x] Aligner les étapes sur les 3 plateformes : qualité, sécurité, build, déploiement.
  - [x] Configurer connexion Git ↔ CI/CD ↔ Harbor ↔ Kubernetes/ArgoCD.
  - [x] Ajouter publication automatique des artefacts générés (images, rapports, manifests).

### 6) Qualité et sécurité (shift-left)
- [x] **6.1 Qualité de base**
  - [x] Configurer lint frontend/backend.
  - [x] Configurer tests unitaires frontend/backend.
  - [x] Configurer builds de production.
- [x] **6.2 Scans sécurité**
  - [x] Intégrer **Snyk** (dépendances/code selon configuration).
  - [x] Intégrer **Trivy** (images/filesystem).
  - [x] Intégrer **Checkov** (IaC/Kubernetes/Helm/Ansible selon périmètre).
  - [x] Intégrer **GitGuardian** (détection de secrets).
- [x] **6.3 Rapports et gates**
  - [x] Générer/publier les rapports de sécurité dans la CI.
  - [x] Définir les règles de blocage/promotion (seuils, fail conditions).

### 7) Registre d’artefacts (Harbor)
- [x] **7.1 Déploiement Harbor**
  - [x] Déployer Harbor sur K3S (via rôle Ansible/Helm selon conception).
  - [x] Configurer accès, TLS/certificats (ou config locale), stockage.
- [x] **7.2 Configuration Harbor**
  - [x] Créer automatiquement les projets Harbor nécessaires (frontend/backend ou app).
  - [x] Configurer comptes/robots/permissions pour CI/CD.
- [x] **7.3 Intégration build/deploy**
  - [x] Pousser les images Docker vers Harbor depuis les pipelines.
  - [x] Utiliser Harbor comme source d’images dans les charts Helm/values.

### 8) Gestion des secrets (Vault)
- [x] **8.1 Déploiement Vault**
  - [x] Déployer HashiCorp Vault (rôle Ansible).
  - [x] Initialiser/configurer (auth, policies, secrets engine) de façon automatisée/sécurisée.
- [x] **8.2 Centralisation des secrets**
  - [x] Définir la structure des secrets applicatifs (dev/stage/prod, frontend/backend).
  - [x] Stocker les secrets sensibles (registry, DB, API keys, tokens Slack/Sonar etc.).
- [x] **8.3 Intégrations**
  - [x] Intégrer Vault aux pipelines CI/CD (récupération secrets à l’exécution).
  - [x] Permettre l’utilisation des secrets dans Kubernetes (mécanisme choisi et documenté).

### 9) Analyse qualité du code (SonarQube)
- [x] **9.1 Déploiement SonarQube**
  - [x] Déployer SonarQube sur la plateforme (rôle Ansible).
  - [x] Configurer projet(s), tokens, quality gate.
- [x] **9.2 Intégration CI/CD**
  - [x] Ajouter étape d’analyse SonarQube dans les 3 pipelines.
  - [x] Publier les rapports/résultats de Quality Gate.
  - [x] Bloquer la promotion des artefacts si Quality Gate échoue.

### 10) Observabilité (Prometheus / Grafana / OpenTelemetry)
- [x] **10.1 Prometheus**
  - [x] Déployer Prometheus sur K3S.
  - [x] Configurer scraping des pods/nœuds et des services app.
  - [x] Collecter métriques cluster + métriques frontend/backend.
- [x] **10.2 Grafana**
  - [x] Déployer Grafana (Helm).
  - [x] Configurer datasource Prometheus automatiquement.
  - [x] Générer un dashboard Grafana dédié à l’application (frontend/backend/cluster).
- [x] **10.3 Instrumentation OpenTelemetry**
  - [x] Instrumenter le frontend Next.js avec OpenTelemetry.
  - [x] Instrumenter le backend Express avec OpenTelemetry.
  - [x] Configurer l’export des traces (collector/backend de traces choisi).
- [x] **10.4 Traces distribuées**
  - [x] Vérifier la propagation de contexte entre frontend et backend.
  - [x] Visualiser les flux de communication et latences.
  - [x] Documenter l’usage pour l’analyse de performance.

### 11) GitOps et déploiement continu (ArgoCD + K3S)
- [x] **11.1 Manifestes GitOps**
  - [x] Générer la structure GitOps (apps/envs/values/manifests).
  - [x] Définir les Applications ArgoCD (frontend, backend, éventuellement addons).
- [x] **11.2 ArgoCD**
  - [x] Configurer ArgoCD pour synchro automatique des environnements Kubernetes.
  - [x] Connecter ArgoCD au dépôt Git (GitHub/GitLab).
  - [x] Paramétrer stratégie de sync (auto-sync, prune, self-heal selon choix).
- [x] **11.3 Déploiement sur K3S**
  - [x] Déployer l’application sur le cluster K3S (3 nœuds).
  - [x] Vérifier le déploiement frontend/backend et l’exposition des services.
- [x] **11.4 Notifications Slack**
  - [x] Configurer notifications Slack pour pipelines CI/CD.
  - [x] Configurer notifications Slack pour déploiements/sync ArgoCD.
  - [x] Tester les notifications (succès/échec).

### 12) Validation (portfolio + tests bout en bout)
- [ ] **12.1 Adapter le portfolio en microservices**
  - [ ] Reprendre le portfolio des activités précédentes.
  - [ ] Le restructurer en frontend Next.js + backend Express.
  - [ ] Vérifier le fonctionnement local (API + UI).
- [ ] **12.2 Utiliser le template Backstage**
  - [ ] Générer l’ensemble des composants via le template.
  - [ ] Vérifier le dépôt GitHub/GitLab généré automatiquement.
  - [ ] Vérifier l’enregistrement des composants dans le catalogue Backstage.
- [ ] **12.3 Tester les CI/CD**
  - [ ] Générer les pipelines GitHub Actions, GitLab CI/CD et Jenkins.
  - [ ] Tester au moins **2 des 3** plateformes CI/CD de bout en bout.
  - [ ] Capturer les exécutions CI/CD (preuves).
- [ ] **12.4 Déployer et vérifier la plateforme**
  - [ ] Déployer via ArgoCD sur K3S.
  - [ ] Vérifier Harbor (push/pull images, projets).
  - [ ] Vérifier Vault (secrets disponibles/intégrés).
  - [ ] Vérifier SonarQube (analyse + quality gate).
  - [ ] Vérifier Prometheus/Grafana (métriques + dashboard).
  - [ ] Vérifier OpenTelemetry (traces distribuées frontend↔backend).
  - [ ] Capturer les déploiements Kubernetes et le catalogue Backstage.

### 13) Livrables et documentation finale
- [ ] **13.1 Packaging des livrables techniques**
  - [ ] Code source du template Backstage.
  - [ ] Dépôt généré (GitHub ou GitLab) avec app + configs.
  - [ ] Configuration Ansible complète (roles, tasks, handlers, vars, templates).
  - [ ] Charts Helm frontend/backend + values.
  - [ ] Pipelines GitHub Actions, GitLab CI/CD, Jenkinsfile.
  - [ ] Configurations Harbor, Vault, SonarQube, Prometheus, Grafana, OpenTelemetry, ArgoCD/GitOps.
- [ ] **13.2 Preuves et documentation**
  - [ ] Captures d’écran exécutions CI/CD (au moins 2 plateformes testées).
  - [ ] Captures d’écran déploiements Kubernetes/ArgoCD.
  - [ ] Captures d’écran catalogue Backstage/TechDocs.
  - [ ] Rédiger la documentation technique (architecture, choix d’implémentation, étapes de déploiement, validation).

---

## Ordre recommandé (dépendances)
1. **T1 → T2** : base template + génération app (pré-requis pour tout le reste).  
2. **T4 + T5** : Helm et pipelines (définissent le format de build/deploy).  
3. **T3 + T7 + T8 + T9 + T10** : Ansible + services plateforme (infra/outillage).  
4. **T11** : GitOps/ArgoCD (branche l’app sur la plateforme).  
5. **T6** : durcir qualité/sécurité (peut être fait en parallèle, mais à valider avant finalisation).  
6. **T12 → T13** : validation bout en bout puis packaging des livrables.

**Critère de fin (DoD) :** l’app portfolio microservices est générée par le template, déployée sur K3S via ArgoCD, avec 2 CI/CD testées, outils (Harbor/Vault/SonarQube/Prometheus/Grafana/OpenTelemetry) opérationnels, et tous les composants référencés dans Backstage avec preuves/documentation.