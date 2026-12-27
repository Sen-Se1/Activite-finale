#!/usr/bin/env bash
# Validation statique du template "Platform Engineering" (T1.1)
# Usage: ./scripts/validate-template.sh [chemin_du_template]
set -euo pipefail

TEMPLATE_DIR="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
cd "$TEMPLATE_DIR"

python3 - <<'PY'
import re
import sys
from pathlib import Path
import yaml

root = Path.cwd()
errors = []

def fail(msg):
    errors.append(msg)

# 1. Descripteur template.yaml
try:
    doc = yaml.safe_load((root / "template.yaml").read_text())
except Exception as exc:
    fail(f"template.yaml invalide : {exc}")
    doc = None

if doc:
    for key, expected in [("apiVersion", "scaffolder.backstage.io/v1beta3"), ("kind", "Template")]:
        if doc.get(key) != expected:
            fail(f"template.yaml : {key} doit valoir {expected}")
    spec = doc.get("spec", {})
    if not spec.get("owner"):
        fail("template.yaml : spec.owner manquant")
    if not spec.get("parameters"):
        fail("template.yaml : spec.parameters manquant")
    if not spec.get("steps"):
        fail("template.yaml : spec.steps manquant")
    declared = set()
    for group in spec.get("parameters", []):
        declared.update((group.get("properties") or {}).keys())
    required_params = {
        "appName", "description", "owner", "gitAuthorEmail",
        "gitProvider", "gitOwner", "gitlabHost", "createGitlabGroup",
        "ciProvider", "environment", "enableSlackNotifications",
    }
    missing = required_params - declared
    if missing:
        fail(f"Paramètres communs manquants : {', '.join(sorted(missing))}")
    step_ids = {s.get("id") for s in spec.get("steps", [])}
    required_steps = {"logConfig", "fetch", "publishGithub", "ensureGitlabGroup",
                      "publishGitlab", "registerGithub", "registerGitlab"}
    missing_steps = required_steps - step_ids
    if missing_steps:
        fail(f"Étapes manquantes : {', '.join(sorted(missing_steps))}")
    if not spec.get("output"):
        fail("template.yaml : spec.output manquant")

# 2. Arborescence attendue du skeleton
expected_dirs = [
    "docs", "scripts",
    "skeleton/docs", "skeleton/apps/frontend", "skeleton/apps/backend",
    "skeleton/ansible/inventories", "skeleton/ansible/playbooks",
    "skeleton/ansible/group_vars", "skeleton/ansible/host_vars",
    "skeleton/ansible/roles", "skeleton/ansible/templates",
    "skeleton/charts/frontend",
    "skeleton/charts/backend", "skeleton/ci/github", "skeleton/ci/gitlab",
    "skeleton/ci/jenkins", "skeleton/gitops/apps",
    "skeleton/gitops/environments", "skeleton/observability/prometheus",
    "skeleton/observability/grafana", "skeleton/observability/opentelemetry",
    "skeleton/security", "skeleton/scripts",
]
for d in expected_dirs:
    if not (root / d).is_dir():
        fail(f"Dossier manquant : {d}")

# 3. Fichiers Nunjucks : délimiteurs équilibrés et YAML substitué valide
example = {
    "appName": "portfolio", "description": "Portfolio Plateforme",
    "owner": "user:development/guest", "gitAuthorName": "Sen-Se1",
    "gitAuthorEmail": "dev@example.com", "gitProvider": "github",
    "gitOwner": "Sen-Se1", "repoName": "portfolio",
    "repoVisibility": "private",
    "gitlabHost": "gitlab.com", "createGitlabGroup": False,
    "gitHost": "github.com", "gitTreePath": "/tree/main",
    "ciProvider": "github-actions",
    "environment": "dev", "domain": "localhost", "harborHost": "harbor.local",
    "imageTag": "1.0.0", "replicas": 1,
    "slackChannel": "#platform-notifications",
    "enableSlackNotifications": True, "k3sClusterName": "k3s-platform",
}
pattern = re.compile(r"\$\{\{\s*([a-zA-Z0-9_. |]+?)\s*\}\}")

def substitute(text):
    text = re.sub(r"\{%-?\s*(raw|endraw)\s*-?%\}", "", text)
    def repl(match):
        expr = match.group(1).strip()
        key = expr.split("||")[-1].strip() if "||" in expr else expr
        key = key.split()[-1] if " or " in key else key
        if key.startswith("values."):
            key = key[len("values."):]
        return str(example.get(key, "PLACEHOLDER"))
    return pattern.sub(repl, text)

njk_files = sorted((root / "skeleton").rglob("*.njk"))
if not njk_files:
    fail("Aucun fichier .njk dans skeleton/")

for path in njk_files:
    content = path.read_text()
    if content.count("${{") != len(pattern.findall(content)):
        fail(f"{path.relative_to(root)} : délimiteurs ${{{{ ... }}}} déséquilibrés")
    for placeholder in pattern.findall(content):
        key = placeholder.strip().split()[-1]
        if key.startswith("values.") and key[len("values."):] not in example:
            fail(f"{path.relative_to(root)} : variable inconnue ${{{{ {placeholder} }}}}")
    if path.name.endswith((".yaml.njk", ".yml.njk")):
        try:
            list(yaml.safe_load_all(substitute(content)))
        except Exception as exc:
            fail(f"{path.relative_to(root)} : YAML généré invalide : {exc}")

# 4. Documentation et conventions
for f in ["README.md", "CONVENTIONS.md", "PARAMETERS.md", "docs/mkdocs.yml",
          "docs/docs/index.md", "docs/docs/architecture.md", "docs/docs/usage.md",
          "docs/docs/parameters.md", "docs/docs/conventions.md", "docs/docs/validation.md",
          "skeleton/mkdocs.yml.njk", "skeleton/docs/index.md.njk",
          "skeleton/docs/architecture.md.njk", "skeleton/docs/usage.md.njk"]:
    if not (root / f).is_file():
        fail(f"Fichier manquant : {f}")

# 5. TechDocs : nav cohérent et annotation backstage.io/techdocs-ref
for mkdocs_path, docs_dir, ext in [
    (root / "docs/mkdocs.yml", root / "docs/docs", ".md"),
    (root / "skeleton/mkdocs.yml.njk", root / "skeleton/docs", ".md.njk"),
]:
    if mkdocs_path.is_file():
        try:
            cfg = yaml.safe_load(substitute(mkdocs_path.read_text()))
            nav = cfg.get("nav", [])
            if not nav:
                fail(f"{mkdocs_path.relative_to(root)} : nav vide")
            for item in nav:
                for target in (item.values() if isinstance(item, dict) else []):
                    candidates = [docs_dir / target]
                    if ext == ".md.njk":
                        candidates.append(docs_dir / (target + ".njk"))
                    if not any(p.is_file() for p in candidates):
                        fail(f"{mkdocs_path.relative_to(root)} : page nav manquante {target}")
        except Exception as exc:
            fail(f"{mkdocs_path.relative_to(root)} : YAML invalide : {exc}")

if doc:
    ref = ((doc.get("metadata") or {}).get("annotations") or {}).get("backstage.io/techdocs-ref", "")
    if not ref.startswith("dir:"):
        fail("template.yaml : annotation backstage.io/techdocs-ref 'dir:...' manquante")
    else:
        ref_dir = (root / ref[len("dir:"):]).resolve()
        if not (ref_dir / "mkdocs.yml").is_file():
            fail(f"template.yaml : pas de mkdocs.yml dans {ref_dir}")

# 6. Catalogue généré (T2.4) : entités, TechDocs, source-location et enregistrement auto
catalog_path = root / "skeleton/catalog-info.yaml.njk"
if catalog_path.is_file():
    entities = list(yaml.safe_load_all(substitute(catalog_path.read_text())))
    kinds = [e.get("kind") for e in entities if isinstance(e, dict)]
    expected_kinds = ["System", "Component", "Component", "API", "Resource", "Resource"]
    if kinds != expected_kinds:
        fail(f"skeleton/catalog-info.yaml.njk : entités attendues {expected_kinds}, obtenues {kinds}")
    for e in entities:
        if not isinstance(e, dict):
            continue
        name = (e.get("metadata") or {}).get("name", "<sans nom>")
        ann = (e.get("metadata") or {}).get("annotations") or {}
        docs_ref = str(ann.get("backstage.io/techdocs-ref", ""))
        if not (docs_ref.startswith("url:https://") and docs_ref.endswith("/tree/main")):
            fail(f"catalog-info.yaml.njk : {name} sans backstage.io/techdocs-ref: url:.../tree/main")
        if not str(ann.get("backstage.io/source-location", "")).startswith("url:https://"):
            fail(f"catalog-info.yaml.njk : {name} sans backstage.io/source-location valide")
    if "values.gitHost" not in catalog_path.read_text() or "values.gitTreePath" not in catalog_path.read_text():
        fail("catalog-info.yaml.njk : utiliser values.gitHost et values.gitTreePath (GitHub / GitLab auto-hébergé)")
    if doc:
        steps = {s.get("id"): s for s in doc["spec"]["steps"]}
        for step_id in ["registerGithub", "registerGitlab"]:
            step = steps.get(step_id) or {}
            if step.get("action") != "catalog:register" or step.get("input", {}).get("catalogInfoPath") != "/catalog-info.yaml":
                fail(f"template.yaml : étape {step_id} incomplète pour l'enregistrement automatique")
        outputs = doc["spec"].get("output", {}).get("links", [])
        entity_refs = [
            str(link.get("entityRef", "")).replace("${{ parameters.appName }}", example["appName"])
            for link in outputs
        ]
        for ref in ["system:default/portfolio",
                    "component:default/portfolio-frontend",
                    "component:default/portfolio-backend"]:
            if ref not in entity_refs:
                fail(f"template.yaml : lien de sortie catalogue manquant pour {ref}")
else:
    fail("skeleton/catalog-info.yaml.njk manquant")

# 7. Structure Ansible (T3.1) : inventaire 3 nœuds, group_vars, rôles, conventions de secrets
ansible = root / "skeleton/ansible"
for f in ["ansible.cfg", "requirements.yml", "README.md.njk", "site.yaml.njk",
          "inventories/hosts.ini.njk", "inventories/hosts.local.ini.example.njk",
          "group_vars/all.yaml.njk", "group_vars/k3s_cluster.yaml.njk",
          "group_vars/masters.yaml.njk", "group_vars/workers.yaml.njk",
          "group_vars/secrets.yaml.example.njk", "templates/README.md.njk"]:
    if not (ansible / f).is_file():
        fail(f"skeleton/ansible/{f} manquant")

inv = ansible / "inventories/hosts.ini.njk"
if inv.is_file():
    txt = inv.read_text()
    for marker in ["[k3s_cluster:children]", "[masters]", "[workers]",
                   "k3s-master-1", "k3s-worker-1", "k3s-worker-2"]:
        if marker not in txt:
            fail(f"ansible/inventories/hosts.ini.njk : marqueur manquant {marker}")

all_vars = ansible / "group_vars/all.yaml.njk"
if all_vars.is_file():
    txt = all_vars.read_text()
    for var in ["app_namespace:", "harbor_host:", "vault_path_prefix:", "sonar_project_keys:", "grafana_dashboard_uid:"]:
        if var not in txt:
            fail(f"ansible/group_vars/all.yaml.njk : variable manquante {var}")
    if "lookup('env'," not in txt:
        fail("ansible/group_vars/all.yaml.njk : utiliser lookup('env', ...) pour les secrets/SSH")

for role in ["common", "k3s", "argocd", "jenkins", "harbor", "prometheus", "grafana", "vault", "sonarqube"]:
    rdir = ansible / "roles" / role
    for f in ["defaults/main.yml", "vars/main.yml", "tasks/main.yml",
              "handlers/main.yml", "meta/main.yml"]:
        if not (rdir / f).is_file():
            fail(f"skeleton/ansible/roles/{role}/{f} manquant")
    for d in ["templates", "files"]:
        if not (rdir / d).is_dir():
            fail(f"skeleton/ansible/roles/{role}/{d}/ manquant")

gitignore = root / "skeleton/.gitignore"
if gitignore.is_file():
    for entry in ["ansible/.vault_pass", "ansible/group_vars/secrets.yaml", "ansible/inventories/hosts.local.ini"]:
        if entry not in gitignore.read_text():
            fail(f"skeleton/.gitignore : entrée manquante {entry}")

if errors:
    print("ÉCHEC :")
    for e in errors:
        print(" -", e)
    sys.exit(1)

print(f"OK : template.yaml, {len(njk_files)} fichiers .njk, {len(expected_dirs)} dossiers et documentation validés.")
PY
