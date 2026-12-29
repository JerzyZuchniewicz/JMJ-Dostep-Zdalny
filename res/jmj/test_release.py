import importlib.util
from pathlib import Path
import tempfile
import types
import unittest
import os

from prepare_release import build_info, notice_text, rtf


class ReleaseTests(unittest.TestCase):
    def test_source_offer_has_no_repository_or_owner(self):
        for edition in ("Klient", "Serwis"):
            info = build_info(edition)
            self.assertRegex(info["source_url"], r"^https://drive[.]google[.]com/file/d/[A-Za-z0-9_-]{20,}/view$")
            self.assertNotIn("repository", info)
            self.assertNotIn("github", notice_text(info).lower())
            self.assertIn(info["source_url"], notice_text(info))
            self.assertIn(edition, notice_text(info))
            self.assertLess(notice_text(info).index("JMJ Sp."), notice_text(info).index("RustDesk"))
        with self.assertRaises(ValueError):
            build_info("unknown")
        self.assertNotEqual(build_info("Klient")["product_id"], build_info("Serwis")["product_id"])

    def test_polish_name_and_license_are_preserved_in_rtf(self):
        result = rtf("JMJ Dostęp Zdalny\nGNU {AGPL} \\ license")
        self.assertIn(r"Dost\u281?p", result)
        self.assertIn(r"\{AGPL\}", result)
        self.assertIn(r"\\ license", result)
        result.encode("ascii")

    @unittest.skipIf(os.name == "nt", "Windows executes the real PE in the MSI smoke test")
    def test_msi_preprocessor_executes_path_with_spaces_and_polish_letters(self):
        path = Path(__file__).resolve().parents[1] / "msi/preprocess.py"
        spec = importlib.util.spec_from_file_location("msi_preprocess", path)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory(prefix="JMJ test ") as tmp:
            executable = Path(tmp) / "JMJ Dostęp Zdalny.exe"
            executable.write_text('#!/bin/sh\ncase "$1" in\n--version) echo 1.5.4;;\n--build-date) echo "2026-12-07 12:00";;\nesac\n')
            executable.chmod(0o700)
            args = types.SimpleNamespace(version="", revision_version=1)
            self.assertTrue(module.init_global_vars(Path(tmp), "JMJ Dostęp Zdalny", args))
            self.assertEqual(module.g_version, "1.5.4.1")
            self.assertEqual(module.g_build_date, "2026-12-07 12:00")


if __name__ == "__main__":
    unittest.main()
