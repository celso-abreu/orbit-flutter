#!/usr/bin/env python3
"""Gera docs/ai/SYMBOL_INDEX.md: indice de simbolos Dart de apps/orbit_flutter/lib.

Uso:
  python3 tools/gen_project_map.py           # reescreve o indice
  python3 tools/gen_project_map.py --check   # falha (exit 1) se o indice estiver desatualizado
  python3 tools/gen_project_map.py --stdout  # imprime sem gravar

Somente biblioteca padrao. Saida deterministica (sem datas).
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "apps" / "orbit_flutter" / "lib"
OUT = ROOT / "docs" / "ai" / "SYMBOL_INDEX.md"

SKIP_SUFFIXES = (".g.dart", ".freezed.dart")
TYPE_RE = re.compile(
    r"^(?:(?:abstract|final|base|sealed|interface|mixin)\s+)*"
    r"(class|enum|mixin|extension type|extension|typedef)\s+(\w+)"
)
CONST_RE = re.compile(r"^(?:const|final)\s+(?:[\w<>?,\s]+?\s)?(_?\w+)\s*=")
FUNC_RE = re.compile(r"^(?:Future<[^>]*>|Future|void|bool|int|double|String|Widget|[A-Z]\w*)\??\s+(_?\w+)\s*\(")
METHOD_RE = re.compile(
    r"^  (?:static\s+)?(?:Future<[^>]*>|Future|void|bool|int|double|String\??|Widget|[A-Z]\w*\??(?:<[^>]*>)?)\s+(_?\w+)\s*\("
)
SKIP_METHODS = {"build", "dispose", "initState", "didChangeDependencies", "didUpdateWidget", "createState"}


def last_content_line(lines, start, end):
    """Ultima linha nao vazia entre start..end (1-based, inclusivo)."""
    for i in range(end, start - 1, -1):
        if lines[i - 1].strip():
            return i
    return start


def index_file(path):
    lines = path.read_text(encoding="utf-8").splitlines()
    n = len(lines)
    tops = []  # (linha, tipo, nome)
    for i, line in enumerate(lines, 1):
        if not line or line[0] in " \t/@}{)]":
            continue
        m = TYPE_RE.match(line)
        if m:
            tops.append((i, m.group(1), m.group(2)))
            continue
        m = CONST_RE.match(line)
        if m:
            tops.append((i, "const", m.group(1)))
            continue
        m = FUNC_RE.match(line)
        if m and not line.startswith(("import", "export", "part")):
            tops.append((i, "func", m.group(1)))
    rows = []
    for idx, (start, kind, name) in enumerate(tops):
        limit = tops[idx + 1][0] - 1 if idx + 1 < len(tops) else n
        end = last_content_line(lines, start, limit)
        rows.append((name, kind, start, end, 0))
        if kind == "class" and name.endswith("State"):
            for j in range(start + 1, end + 1):
                m = METHOD_RE.match(lines[j - 1])
                if m and m.group(1) not in SKIP_METHODS:
                    rows.append((m.group(1), "method", j, j, 1))
    return n, path.stat().st_size, rows


def render():
    out = [
        "# Indice de simbolos",
        "",
        "Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:",
        "`python3 tools/gen_project_map.py`.",
        "",
        "Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.",
        "",
    ]
    files = sorted(p for p in LIB.rglob("*.dart") if not p.name.endswith(SKIP_SUFFIXES))
    for path in files:
        n, size, rows = index_file(path)
        rel = path.relative_to(ROOT).as_posix()
        out += [f"## `{rel}` ({n} linhas, {size / 1024:.1f} KB)", "", "| Simbolo | Tipo | Linhas |", "|---|---|---|"]
        for name, kind, start, end, depth in rows:
            label = f"  `.{name}`" if depth else f"`{name}`"
            span = f"{start}" if start == end else f"{start}-{end}"
            out.append(f"| {label} | {kind} | {span} |")
        out.append("")
    return "\n".join(out).rstrip() + "\n"


def main():
    if not LIB.is_dir():
        print(f"erro: {LIB} nao encontrado", file=sys.stderr)
        return 2
    text = render()
    if "--stdout" in sys.argv:
        sys.stdout.write(text)
        return 0
    if "--check" in sys.argv:
        current = OUT.read_text(encoding="utf-8") if OUT.exists() else ""
        if current != text:
            print("SYMBOL_INDEX.md desatualizado. Rode: python3 tools/gen_project_map.py", file=sys.stderr)
            return 1
        print("SYMBOL_INDEX.md em dia.")
        return 0
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(text, encoding="utf-8")
    print(f"gerado: {OUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
