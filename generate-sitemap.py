#!/usr/bin/env python3
"""Generate docs/sitemap.xml from committed HTML pages in docs/."""

from __future__ import annotations

import pathlib
import subprocess
import sys
from xml.sax.saxutils import escape

BASE_URL = "https://bramp.net/khan-index"
DOCS_DIR = pathlib.Path(__file__).resolve().parent / "docs"
OUTPUT_PATH = DOCS_DIR / "sitemap.xml"


def git_lastmod(path: pathlib.Path) -> str | None:
    """Return the latest git committer date (ISO-8601) for path, or None."""
    rel = path.relative_to(DOCS_DIR.parent)
    result = subprocess.run(
        ["git", "log", "-1", "--format=%cI", "--", str(rel)],
        cwd=DOCS_DIR.parent,
        check=True,
        capture_output=True,
        text=True,
    )
    value = result.stdout.strip()
    return value or None


def main() -> int:
    pages = sorted(
        DOCS_DIR.glob("*.html"),
        key=lambda p: (0 if p.name == "index.html" else 1, p.name),
    )
    if not pages:
        print("No HTML files found in docs/", file=sys.stderr)
        return 1

    lines = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">',
    ]
    for page in pages:
        loc = f"{BASE_URL}/" if page.name == "index.html" else f"{BASE_URL}/{page.name}"
        lastmod = git_lastmod(page)
        lines.append("  <url>")
        lines.append(f"    <loc>{escape(loc)}</loc>")
        if lastmod is not None:
            lines.append(f"    <lastmod>{escape(lastmod)}</lastmod>")
        lines.append("  </url>")
    lines.append("</urlset>")

    OUTPUT_PATH.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Wrote {OUTPUT_PATH.relative_to(DOCS_DIR.parent)} with {len(pages)} URLs")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
