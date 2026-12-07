"""Prepare JMJ provenance, AGPL notice and complete tracked-source archive."""
import argparse
import io
import json
from pathlib import Path
import re
import subprocess
import tarfile

ROOT = Path(__file__).resolve().parents[2]


def build_info(repository, commit):
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_.-]*/[A-Za-z0-9][A-Za-z0-9_.-]*", repository):
        raise ValueError("Invalid repository name")
    if repository.lower() == "rustdesk/rustdesk":
        raise ValueError("Build JMJ from its own public fork")
    if not re.fullmatch(r"[0-9a-f]{40}", commit):
        raise ValueError("A full Git commit is required")
    return {
        "product": "JMJ Dostęp Zdalny",
        "jmj_version": "1.0.0",
        "rustdesk_version": "1.5.4",
        "upstream_commit": "244a2dc3e66453747902824b618f5a73dfd17d80",
        "repository": repository,
        "commit": commit,
        "source_url": f"https://github.com/{repository}/tree/{commit}",
        "license": "AGPL-3.0",
        "profile": "public",
    }


def rtf(text):
    def escape(char):
        if char in "\\{}":
            return "\\" + char
        if char == "\n":
            return "\\par\n"
        if ord(char) > 127:
            return "\\u%d?" % (ord(char) if ord(char) < 32768 else ord(char) - 65536)
        return char
    return "{\\rtf1\\ansi\\ansicpg1250\\deff0{\\fonttbl{\\f0 Arial;}}\\f0\\fs20\n" + "".join(map(escape, text)) + "}"


def prepare(info):
    url = info["source_url"]
    (ROOT / "flutter/lib/jmj_build_info.dart").write_text(
        "// Generated for the exact release commit.\n"
        f"const jmjSourceUrl = '{url}';\n"
        "const jmjReleaseLabel = 'JMJ 1.0.0 — RustDesk 1.5.4';\n",
        encoding="utf-8",
    )
    notice = (
        "JMJ Dostęp Zdalny 1.0.0\n"
        "Zmodyfikowane wydanie RustDesk 1.5.4. Zmiany JMJ: 7 grudnia 2026.\n"
        "Copyright © 2026 Purslane Tech Pte. Ltd. and RustDesk contributors.\n"
        "Branding i pakowanie JMJ: JMJ Sp. z o.o.\n"
        "Licencja: GNU Affero General Public License, version 3.\n\n"
        f"Kod źródłowy dokładnie tej wersji, wraz ze skryptami budowy:\n{url}\n"
        "Kompletny pakiet źródeł: JMJ-Dostep-Zdalny-1.0.0-source.tar.gz.\n"
        "Dostęp do źródeł jest bezpłatny. Pełny tekst licencji: plik LICENCE.\n\n"
        "Pierwsze wydanie korzysta z publicznych serwerów projektu RustDesk.\n"
        "Serwer ALPLAST i przełącznik profili są planowane w kolejnym etapie.\n"
    )
    out = ROOT / "jmj-release"
    out.mkdir(exist_ok=True)
    (out / "SOURCE-INFO.json").write_text(json.dumps(info, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (out / "ZRODLA-I-LICENCJA.txt").write_text(notice, encoding="utf-8")
    license_text = (ROOT / "LICENCE").read_text(encoding="utf-8")
    (out / "LICENCE").write_text(license_text, encoding="utf-8")
    (ROOT / "res/msi/Package/License.rtf").write_text(rtf(notice + "\n" + license_text), encoding="ascii")


def archive_sources(destination, info):
    paths = subprocess.check_output(
        ["git", "ls-files", "--recurse-submodules", "-z"], cwd=ROOT
    ).decode("utf-8").split("\0")
    destination = Path(destination).resolve()
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tarfile.open(destination, "w:gz") as archive:
        for path in sorted(filter(None, paths)):
            source = ROOT / path
            if not source.is_file() and not source.is_symlink():
                raise ValueError(f"Missing source: {path}")
            archive.add(source, arcname="JMJ-Dostep-Zdalny/" + path, recursive=False)
        data = (json.dumps(info, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
        entry = tarfile.TarInfo("JMJ-Dostep-Zdalny/SOURCE-INFO.json")
        entry.size = len(data)
        archive.addfile(entry, io.BytesIO(data))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--repository", required=True)
    parser.add_argument("--commit", required=True)
    parser.add_argument("--archive")
    args = parser.parse_args()
    info = build_info(args.repository, args.commit)
    actual = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    if actual != args.commit:
        raise SystemExit("The source commit does not match the requested release")
    prepare(info)
    if args.archive:
        archive_sources(args.archive, info)
