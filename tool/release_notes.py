"""Render the GitHub release page from the four packaged downloads."""

import os
from pathlib import Path
from string import Template
import sys
from urllib.parse import quote

repo = os.environ["GITHUB_REPOSITORY"]
version = os.environ["VERSION"]
tag = quote(f"v{version}", safe="")
base = f"https://github.com/{repo}/releases/download/{tag}"
images = f"https://raw.githubusercontent.com/{repo}/{os.environ['GITHUB_SHA']}/docs"
template = Template(Path(".github/release-notes.md").read_text(encoding="utf-8"))

downloads = {}
for platform, suffix in {
    "android": "android.apk",
    "windows": "windows-x64.zip",
    "macos": "macos.dmg",
    "linux": "linux-x64.AppImage",
}.items():
    name = f"Quran-{version.replace('+', '-')}-{suffix}"
    size = (Path("dist") / name).stat().st_size
    if not size:
        sys.exit(f"Empty release file: {name}")
    downloads[platform] = f"{base}/{name}"
    downloads[f"{platform}_size"] = f"{size / 1_000_000:.1f} MB"

print(template.substitute(images=images, changes=sys.stdin.read().strip(), **downloads))
