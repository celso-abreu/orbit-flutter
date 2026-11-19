#!/usr/bin/env python3
"""Validate an Orbit APK and write public build info and a file checksum."""

import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import zipfile

PACKAGE = "com.orbitapp.orbit_flutter"
ARM64_ENGINE = "lib/arm64-v8a/liborbit_local_models.so"
CERTIFICATE = re.compile(r"^Signer #\d+ certificate SHA-256 digest: ([0-9a-f]{64})\s*$", re.I | re.M)


def apk_digest(apk):
    digest = hashlib.sha256()
    with apk.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def inspect_apk(apk, build_tools):
    with zipfile.ZipFile(apk) as archive:
        engines = [entry for entry in archive.infolist() if entry.filename == ARM64_ENGINE]
        if len(engines) != 1 or engines[0].file_size == 0:
            raise ValueError(f"APK must contain one nonempty {ARM64_ENGINE}")
        if any(name.lower().endswith(".gguf") for name in archive.namelist()):
            raise ValueError("Model weights must not be bundled in the APK")

    badging = subprocess.check_output([build_tools / "aapt2", "dump", "badging", apk], text=True)
    package_line = next((line for line in badging.splitlines() if line.startswith("package: ")), "")
    fields = dict(re.findall(r"(\w+)='([^']*)'", package_line))
    if fields.get("name") != PACKAGE:
        raise ValueError(f"Unexpected application ID (expected {PACKAGE})")
    if not re.fullmatch(r"[1-9][0-9]*", fields.get("versionCode", "")) or not fields.get("versionName"):
        raise ValueError("APK version name or code is absent or invalid")

    cert_report = subprocess.check_output([build_tools / "apksigner", "verify", "--print-certs", apk], text=True)
    # Record only public fingerprints, not certificate names or the keystore.
    certs = sorted(set(match.lower() for match in CERTIFICATE.findall(cert_report)))
    if not certs:
        raise ValueError("No signer certificate found in apksigner output")
    return {
        "application_id": PACKAGE,
        "version_name": fields["versionName"],
        "version_code": int(fields["versionCode"]),
        "engine_abi": "arm64-v8a",
        "signer_certificate_sha256": certs,
        "apk_sha256": apk_digest(apk),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("--build-tools", type=Path, required=True)
    parser.add_argument("--source-commit")
    parser.add_argument("--build-commit")
    parser.add_argument("--signing", choices=("unknown", "temporary", "configured"), default="unknown")
    args = parser.parse_args()

    apk = args.apk.resolve()
    try:
        info = inspect_apk(apk, args.build_tools.resolve())
        info.update(source_commit=args.source_commit, build_commit=args.build_commit, signing=args.signing)
        report = json.dumps(info, indent=2) + "\n"
        apk.with_name("apk-info.json").write_text(report, encoding="utf-8")
        apk.with_name(apk.name + ".sha256").write_text(f"{info['apk_sha256']}  {apk.name}\n", encoding="utf-8")
    except (OSError, ValueError, zipfile.BadZipFile, subprocess.CalledProcessError) as error:
        print(f"APK verification failed: {error}", file=sys.stderr)
        return 1
    print(report, end="")
    return 0


if __name__ == "__main__":
    sys.exit(main())
