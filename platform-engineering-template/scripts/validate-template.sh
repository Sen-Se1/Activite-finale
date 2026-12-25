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
        "appName", "description", "owner", "gitProvider", "gitOwner",
        "ciProvider", "environment",
    }
    missing = required_params - declared
    if missing:
        fail(f"Paramètres communs manquants : {', '.join(sorted(missing))}")

# 2. Arborescence attendue du skeleton
expected_dirs = [
    "docs", "scripts",
    "skeleton/docs", "skeleton/apps/frontend", "skeleton/apps/backend",
    "skeleton/ansible/inventories", "skeleton/ansible/playbooks",
    "skeleton/ansible/group_vars", "skeleton/ansible/roles",
    "skeleton/ansible/templates", "skeleton/charts/frontend",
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
    "owner": "user:development/guest", "gitProvider": "github",
    "gitOwner": "Sen-Se1", "repoName": "portfolio",
    "repoVisibility": "private", "ciProvider": "github-actions",
    "environment": "dev", "domain": "localhost", "harborHost": "harbor.local",
    "imageTag": "1.0.0", "replicas": 1,
    "slackChannel": "#platform-notifications", "k3sClusterName": "k3s-platform",
}
pattern = re.compile(r"\$\{\{\s*([a-zA-Z0-9_. ]+?)\s*\}\}")

def substitute(text):
    def repl(match):
        expr = match.group(1).strip()
        key = expr.split()[-1] if " or " in expr else expr
        if key.startswith("values."):
            key = key[len("values."):]
        return str(example.get(key, "PLACEHOLDER"))
    return pattern.sub(repl, text)

njk_files = sorted((root / "skeleton").rglob("*.njk"))
if not njk_files:
    fail("Aucun fichier .njk dans skeleton/")

for path in njk_files:
    content = path.read_text()
    if content.count("${{") != content.count("}}"):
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
for f in ["README.md", "CONVENTIONS.md", "PARAMETERS.md", "docs/mkdocs.yml"]:
    if not (root / f).is_file():
        fail(f"Fichier manquant : {f}")

if errors:
    print("ÉCHEC :")
    for e in errors:
        print(" -", e)
    sys.exit(1)

print(f"OK : template.yaml, {len(njk_files)} fichiers .njk, {len(expected_dirs)} dossiers et documentation validés.")
PY
