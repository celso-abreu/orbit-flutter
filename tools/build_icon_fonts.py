#!/usr/bin/env python3
"""Gera e verifica os subconjuntos TTF e as constantes OrbitIcons.

Requer fonttools[woff] apenas para manutenção; não é dependência do aplicativo.
Os originais WOFF2 são fornecidos pelo responsável e não são versionados.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
APP = ROOT / "apps" / "orbit_flutter"
MANIFEST = ROOT / "tools" / "orbit_icons.json"
DART = APP / "lib" / "orbit_icons.dart"
MAX_FONT_BYTES = 64 * 1024


def load_manifest():
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    names = set()
    for font in manifest["fonts"]:
        codepoints = set()
        for icon in font["icons"]:
            name = icon["name"]
            codepoint = int(icon["codepoint"], 16)
            if not re.fullmatch(r"[a-z][a-zA-Z0-9]*", name) or name in names:
                raise ValueError(f"Nome inválido ou duplicado: {name}")
            if not 0xE000 <= codepoint <= 0x10FFFF or codepoint in codepoints:
                raise ValueError(f"Codepoint inválido ou duplicado: {name}")
            names.add(name)
            codepoints.add(codepoint)
    return manifest


def render_dart(manifest):
    lines = [
        "// Gerado por tools/build_icon_fonts.py. Não edite manualmente.",
        "import 'package:flutter/widgets.dart';",
        "",
        "/// Ícones locais selecionados das fontes fornecidas pelo responsável.",
        "/// Marcas dos conectores e o símbolo do Orbit permanecem separados.",
        "@staticIconProvider",
        "abstract final class OrbitIcons {",
    ]
    entries = sorted(
        (icon["name"], font, icon)
        for font in manifest["fonts"]
        for icon in font["icons"]
    )
    for index, (name, font, icon) in enumerate(entries):
        if index:
            lines.append("")
        lines += [
            f"  /// {font['source_family']}: {icon['glyph']}.",
            f"  static const IconData {name} = IconData(",
            f"    {icon['codepoint']},",
            f"    fontFamily: '{font['family']}',",
        ]
        if icon.get("match_text_direction"):
            lines.append("    matchTextDirection: true,")
        lines.append("  );")
    return "\n".join(lines + ["}", ""])


def build_fonts(manifest, sources, tt_font, subset):
    originals = []
    # Verifica todas as fontes antes de gravar qualquer resultado.
    for font in manifest["fonts"]:
        path = sources / font["source_file"]
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        if digest != font["source_sha256"]:
            raise ValueError(f"SHA-256 inesperado para {path.name}")
        original = tt_font(path, recalcTimestamp=False)
        cmap = original.getBestCmap()
        for icon in font["icons"]:
            if cmap.get(int(icon["codepoint"], 16)) != icon["glyph"]:
                raise ValueError(f"Glifo de origem divergente: {icon['name']}")
        originals.append((font, original))

    for font, original in originals:
        options = subset.Options()
        options.layout_features = []  # IconData usa Unicode, não ligaturas.
        options.glyph_names = True
        options.name_IDs = ["*"]
        options.name_languages = ["*"]
        options.name_legacy = True
        options.notdef_outline = True
        options.recalc_timestamp = False
        subsetter = subset.Subsetter(options=options)
        subsetter.populate(
            unicodes=[int(icon["codepoint"], 16) for icon in font["icons"]]
        )
        subsetter.subset(original)
        original.flavor = None  # Flutter nativo precisa de TTF, não WOFF2.
        family = font["family"]
        replacements = {
            1: family,
            3: f"Orbit;{family};subset",
            4: f"{family} Regular",
            6: f"{family}-Regular",
            16: family,
        }
        for record in list(original["name"].names):
            if record.nameID in replacements:
                original["name"].setName(
                    replacements[record.nameID], record.nameID,
                    record.platformID, record.platEncID, record.langID,
                )
        destination = APP / font["asset"]
        destination.parent.mkdir(parents=True, exist_ok=True)
        original.save(destination)
        original.close()
    DART.write_text(render_dart(manifest), encoding="utf-8")


def check_fonts(manifest, tt_font):
    if DART.read_text(encoding="utf-8") != render_dart(manifest):
        raise ValueError("orbit_icons.dart diverge do manifesto; regenere os ícones.")
    pubspec = (APP / "pubspec.yaml").read_text(encoding="utf-8")
    registrations = set(re.findall(
        r"- family: (\w+)\s+fonts:\s+- asset: ([^\s]+)", pubspec
    ))
    for font in manifest["fonts"]:
        path = APP / font["asset"]
        if (font["family"], font["asset"]) not in registrations:
            raise ValueError(f"Fonte não registrada no pubspec: {font['family']}")
        if path.stat().st_size > MAX_FONT_BYTES:
            raise ValueError(f"Fonte excedeu 64 KiB: {path.name}")
        with tt_font(path) as actual:
            if actual.flavor is not None or actual.sfntVersion != "\x00\x01\x00\x00":
                raise ValueError(f"Não é uma fonte TrueType nativa: {path.name}")
            if actual["name"].getDebugName(1) != font["family"]:
                raise ValueError(f"Família interna divergente: {path.name}")
            if actual["name"].getDebugName(0) != font["copyright"]:
                raise ValueError(f"Aviso de copyright não preservado: {path.name}")
            expected = {
                int(icon["codepoint"], 16): icon["glyph"] for icon in font["icons"]
            }
            if actual.getBestCmap() != expected:
                raise ValueError(f"Mapa Unicode divergente: {path.name}")
            for glyph in expected.values():
                if actual["glyf"][glyph].numberOfContours == 0:
                    raise ValueError(f"Glifo vazio: {path.name}/{glyph}")
        print(f"{font['family']}: {len(expected)} ícones, {path.stat().st_size} bytes — OK")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sources", type=Path, help="Pasta com os dois WOFF2 originais")
    parser.add_argument("--check", action="store_true", help="Valida os arquivos sem modificá-los")
    args = parser.parse_args()
    if not args.check and args.sources is None:
        parser.error("informe --sources PASTA ou use --check")
    try:
        from fontTools import subset
        from fontTools.ttLib import TTFont
    except ImportError:
        parser.error("instale a ferramenta de manutenção: pip install 'fonttools[woff]==4.68.0'")
    try:
        manifest = load_manifest()
        if not args.check:
            build_fonts(manifest, args.sources, TTFont, subset)
        check_fonts(manifest, TTFont)
    except (OSError, ValueError) as error:
        print(f"Erro: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
