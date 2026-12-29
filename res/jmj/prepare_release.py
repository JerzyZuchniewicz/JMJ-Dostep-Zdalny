"""Build the JMJ Windows offer from a single clean source tree."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tarfile

ROOT = Path(__file__).resolve().parents[2]
SOURCE_URL = "https://drive.google.com/file/d/1lfe7gjcB2yVLMTAb9Fhi4eU1-xSIt1pe/view"
VERSION = "1.0.3"
PRODUCTS = {"Klient": "JMJ_ZDALNY_KLIENT", "Serwis": "JMJ_ZDALNY_SERWIS"}


def build_info(edition):
    if edition not in PRODUCTS:
        raise ValueError("Invalid JMJ edition")
    return dict(product="JMJ Dostęp Zdalny", edition=edition, product_id=PRODUCTS[edition],
                jmj_version=VERSION, rustdesk_version="1.5.4", license="AGPL-3.0",
                source_url=SOURCE_URL)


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


def notice_text(info):
    role = ("Ta wersja służy do otrzymywania pomocy. Nie inicjuje połączeń z innymi komputerami."
            if info['edition'] == 'Klient' else
            "Ta wersja służy do udzielania i otrzymywania pomocy. Łącz się tylko za zgodą osoby uprawnionej.")
    return f"""JMJ Dostęp Zdalny  {VERSION}  |  {info['edition']}
Wydanie przygotowane przez JMJ Sp. z o.o. w celu zapewnienia zdalnego wsparcia technicznego.

{role}

Zasady korzystania
Zezwalaj na dostęp wyłącznie zaufanym osobom. Połączenie może umożliwić wgląd w ekran, sterowanie komputerem i przesyłanie plików w zakresie nadanych uprawnień. Zakończ sesję, gdy pomoc nie jest już potrzebna. Stały dostęp konfiguruj tylko świadomie. Zamknięcie okna nie zawsze zatrzymuje usługę Windows. Domyślnie używane są publiczne serwery RustDesk.

Z programu korzystasz na własną odpowiedzialność w granicach dopuszczonych prawem. Przed interwencją wykonaj kopię ważnych danych. Informacja ta nie ogranicza praw wynikających z obowiązujących przepisów, umowy serwisowej ani licencji programu.

Podczas instalacji Windows może poprosić o potwierdzenie uprawnień administratora.

Licencja i kod źródłowy
Wydanie zmodyfikowane przez JMJ Sp. z o.o. 29 grudnia 2026 r. na podstawie RustDesk 1.5.4.
Copyright © 2026 Purslane Tech Pte. Ltd. and RustDesk contributors.
GNU Affero General Public License, version 3. Pełny tekst znajduje się także w pliku LICENCE.
Bezpłatne źródła tej wersji wraz ze skryptami budowy
{info['source_url']}
"""


def prepare(info):
    edition = info['edition']
    (ROOT / 'flutter/lib/jmj_build_info.dart').write_text(
        f"const jmjSourceUrl = '{info['source_url']}';\n"
        f"const jmjReleaseLabel = 'JMJ Dostęp Zdalny {VERSION} · {edition} · RustDesk 1.5.4';\n",
        encoding="utf-8")
    notice = notice_text(info)
    out = ROOT / "jmj-release"
    out.mkdir(exist_ok=True)
    (out / "SOURCE-INFO.json").write_text(json.dumps(info, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (out / "ZRODLA-I-LICENCJA.txt").write_text(notice, encoding="utf-8")
    license_text = (ROOT / "LICENCE").read_text(encoding="utf-8")
    (out / "LICENCE").write_text(license_text, encoding="utf-8")
    (ROOT / "res/msi/Package/License.rtf").write_text(rtf(notice + "\n" + license_text), encoding="ascii")


def archive_sources(destination):
    # Call before generating the edition-specific files. Include the build inputs
    # and pinned submodule, omit repo management, private notes and CI output.
    paths = subprocess.check_output(
        ["git", "ls-files", "--recurse-submodules", "-z"], cwd=ROOT
    ).decode("utf-8").split("\0")
    destination = Path(destination).resolve()
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tarfile.open(destination, "w:gz") as archive:
        for path in sorted(filter(None, paths)):
            if path in ("AGENTS.md", "GEMINI.md", ".gitmodules", ".gitignore") or path.startswith("docs/"):
                continue
            if path.startswith(".github/") and not path.startswith((".github/patches/", ".github/actions/")) and path not in (
                ".github/workflows/jmj-windows.yml", ".github/workflows/bridge.yml",
                ".github/workflows/third-party-RustDeskTempTopMostWindow.yml"):
                continue
            source = ROOT / path
            if not source.is_file() or source.is_symlink() or ".git" in source.parts:
                raise ValueError(f"Unexpected source: {path}")
            entry = archive.gettarinfo(str(source), arcname="JMJ-Dostep-Zdalny/" + path)
            entry.uid = entry.gid = entry.mtime = 0
            entry.uname = entry.gname = ""
            with source.open('rb') as stream:
                archive.addfile(entry, stream)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--edition", required=True, choices=PRODUCTS)
    parser.add_argument("--archive")
    args = parser.parse_args()
    if args.edition != os.environ.get('JMJ_EDITION'):
        parser.error("JMJ_EDITION must match the requested edition for the whole build")
    if args.archive:
        archive_sources(args.archive)
    prepare(build_info(args.edition))
