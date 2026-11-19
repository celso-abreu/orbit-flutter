import hashlib
import io
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from contextlib import redirect_stdout
from unittest.mock import patch
import zipfile

from verify_android_apk import ARM64_ENGINE, PACKAGE, inspect_apk, main

BADGING = f"package: name='{PACKAGE}' versionCode='7' versionName='1.0.1'\n"
SIGNATURE = f"Signer #1 certificate DN: CN=Name not needed\nSigner #1 certificate SHA-256 digest: {'A' * 64}\n"


class VerifyAndroidApkTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.apk = self.root / "app-release.apk"
        self.write_apk({ARM64_ENGINE: b"engine"})

    def write_apk(self, entries):
        with zipfile.ZipFile(self.apk, "w") as archive:
            for name, contents in entries.items():
                archive.writestr(name, contents)

    def test_reports_public_identity_and_file_checksum(self):
        argv = ["verify_android_apk.py", str(self.apk), "--build-tools", str(self.root), "--signing", "temporary"]
        with patch("sys.argv", argv), patch("subprocess.check_output", side_effect=[BADGING, SIGNATURE]) as command:
            with redirect_stdout(io.StringIO()):
                self.assertEqual(main(), 0)
        self.assertEqual(command.call_args_list[1].args[0][1:3], ["verify", "--print-certs"])
        report = (self.root / "apk-info.json").read_text(encoding="utf-8")
        info = json.loads(report)
        self.assertEqual(info["application_id"], PACKAGE)
        self.assertEqual(info["version_code"], 7)
        self.assertEqual(info["signer_certificate_sha256"], ["a" * 64])
        self.assertNotIn("Name not needed", report)
        checksum = hashlib.sha256(self.apk.read_bytes()).hexdigest()
        self.assertEqual((self.root / "app-release.apk.sha256").read_text(), f"{checksum}  app-release.apk\n")

    def test_requires_arm64_engine(self):
        for entries in ({}, {ARM64_ENGINE: b""}):
            with self.subTest(entries=entries), self.assertRaisesRegex(ValueError, "nonempty"):
                self.write_apk(entries)
                inspect_apk(self.apk, self.root)

    def test_rejects_weights_in_apk(self):
        self.write_apk({ARM64_ENGINE: b"engine", "assets/weights.GGUF": b"weights"})
        with self.assertRaisesRegex(ValueError, "Model weights"):
            inspect_apk(self.apk, self.root)

    def test_rejects_a_different_application_id(self):
        with patch("subprocess.check_output", return_value=BADGING.replace(PACKAGE, "com.example.other")):
            with self.assertRaisesRegex(ValueError, "application ID"):
                inspect_apk(self.apk, self.root)

    def test_rejects_unsigned_or_unidentified_apk(self):
        with patch("subprocess.check_output", side_effect=[BADGING, subprocess.CalledProcessError(1, "apksigner")]):
            with self.assertRaises(subprocess.CalledProcessError):
                inspect_apk(self.apk, self.root)
        with patch("subprocess.check_output", side_effect=[BADGING, "Verified without known fingerprints"]):
            with self.assertRaisesRegex(ValueError, "No signer certificate"):
                inspect_apk(self.apk, self.root)


if __name__ == "__main__":
    unittest.main()
