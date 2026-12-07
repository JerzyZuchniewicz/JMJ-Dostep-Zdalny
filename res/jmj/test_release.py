import importlib.util
from pathlib import Path
import tempfile
import types
import unittest
import os

from prepare_release import build_info, rtf


class ReleaseTests(unittest.TestCase):
    def test_source_offer_identifies_the_actual_fork_and_full_commit(self):
        commit = "1" * 40
        self.assertEqual(build_info("owner/jmj", commit)["source_url"], f"https://github.com/owner/jmj/tree/{commit}")
        for repository in ("rustdesk/rustdesk", "owner/repo?secret", "../local"):
            with self.assertRaises(ValueError):
                build_info(repository, commit)
        with self.assertRaises(ValueError):
            build_info("owner/jmj", "short")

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
