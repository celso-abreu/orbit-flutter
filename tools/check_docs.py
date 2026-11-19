#!/usr/bin/env python3
"""Verifica a documentacao para agentes de IA. Somente biblioteca padrao.

Uso: python3 tools/check_docs.py
Sai com codigo 1 se encontrar problemas.

Verifica:
  1. arquivos obrigatorios existem;
  2. CLAUDE.md e GEMINI.md importam AGENTS.md; AGENTS.md tem no maximo 150 linhas;
  3. links markdown relativos apontam para arquivos existentes;
  4. caminhos entre crases (`dir/arquivo.ext`) existem;
  5. simbolos entre crases iniciados por `_` ou `Orbit` existem em lib/.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
APP = ROOT / "apps" / "orbit_flutter"
LIB = APP / "lib"

REQUIRED = [
    "AGENTS.md", "CLAUDE.md", "GEMINI.md", ".github/copilot-instructions.md",
    "docs/ai/PROJECT_MAP.md", "docs/ai/ARCHITECTURE.md", "docs/ai/DEPENDENCIES.md",
]
DOCS = REQUIRED + [
    "docs/ai/SYMBOL_INDEX.md", "README.md", "CONTRIBUTING.md", "docs/backlog-orbit.md",
    ".github/pull_request_template.md",
]
AGENTS_MAX_LINES = 150
# Caminhos que nao sao versionados (gerados no CI ou localmente).
UNTRACKED = ("android", ".ci_scaffold", "build", ".dart_tool", "ios", "macos", "windows", "linux")
# Arquivos citados na documentacao que, por seguranca, nunca ficam no repositorio.
NEVER_VERSIONED = {
    "google-services.json",
    "GoogleService-Info.plist",
    "key.properties",
}
SKIP_DIRS = {".git", "build", ".dart_tool", ".ci_scaffold"}
# Bases para resolver caminhos curtos usados nos documentos.
BASES = [ROOT, APP, LIB, ROOT / "docs" / "ai"]
PATH_RE = re.compile(r"^[\w.\-/]+$")
PATH_EXT = (".md", ".dart", ".yaml", ".yml", ".py", ".json", ".plist", ".svg", ".txt")
LINK_RE = re.compile(r"\[[^\]]*\]\(([^)\s]+)\)")
TICK_RE = re.compile(r"`([^`\n]+)`")

errors = []


def err(doc, msg):
    errors.append(f"{doc}: {msg}")


_names = None


def known_names():
    """Nomes de todos os arquivos versionaveis (para citacoes sem diretorio)."""
    global _names
    if _names is None:
        _names = {
            p.name for p in ROOT.rglob("*")
            if p.is_file() and not (set(p.relative_to(ROOT).parts) & SKIP_DIRS)
        }
    return _names


def exists(token):
    is_dir = token.endswith("/")
    token = token.rstrip("/")
    if token in NEVER_VERSIONED:
        return True
    if "/" not in token and not is_dir:
        return token in known_names()
    return any((b / token).exists() for b in BASES)


def lib_text():
    return "\n".join(p.read_text(encoding="utf-8") for p in LIB.rglob("*.dart")) if LIB.is_dir() else ""


def check_required():
    for rel in REQUIRED:
        if not (ROOT / rel).is_file():
            err(rel, "arquivo obrigatorio ausente")
    for rel in ("CLAUDE.md", "GEMINI.md"):
        p = ROOT / rel
        if p.is_file() and "@AGENTS.md" not in p.read_text(encoding="utf-8"):
            err(rel, "deve importar AGENTS.md com @AGENTS.md")
    agents = ROOT / "AGENTS.md"
    if agents.is_file():
        n = len(agents.read_text(encoding="utf-8").splitlines())
        if n > AGENTS_MAX_LINES:
            err("AGENTS.md", f"{n} linhas (maximo {AGENTS_MAX_LINES})")


def strip_fences(text):
    return re.sub(r"```.*?```", "", text, flags=re.S)


def check_doc(rel, source):
    path = ROOT / rel
    if not path.is_file():
        return
    text = path.read_text(encoding="utf-8")
    prose = strip_fences(text)
    for target in LINK_RE.findall(prose):
        if re.match(r"^(https?:|mailto:|#)", target):
            continue
        target = target.split("#")[0]
        if target and not (path.parent / target).exists() and not (ROOT / target).exists():
            err(rel, f"link quebrado: {target}")
    for token in TICK_RE.findall(prose):
        token = token.strip()
        if not PATH_RE.match(token) or "*" in token or token.startswith(("-", "http")):
            continue
        if not ("/" in token or token.endswith(PATH_EXT)):
            continue
        if set(token.strip("/").split("/")) & set(UNTRACKED):
            continue
        if not exists(token):
            err(rel, f"caminho inexistente: {token}")
    if rel in ("docs/ai/PROJECT_MAP.md", "docs/ai/ARCHITECTURE.md", "AGENTS.md"):
        for token in TICK_RE.findall(prose):
            if not re.match(r"^_?[A-Za-z]\w*(\.\w+)*(\(\))?$", token):
                continue
            parts = [p for p in re.sub(r"\(\)$", "", token).split(".") if p]
            if not parts or not (parts[0].startswith("_") or parts[0].startswith("Orbit")):
                continue
            for part in parts:
                if len(part) > 1 and not re.search(rf"\b{re.escape(part)}\b", source):
                    err(rel, f"simbolo nao encontrado em lib/: {part}")
                    break


def main():
    source = lib_text()
    check_required()
    for rel in DOCS:
        check_doc(rel, source)
    if errors:
        print("Problemas encontrados:")
        for e in sorted(set(errors)):
            print(f"  - {e}")
        return 1
    print("Documentacao OK.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
