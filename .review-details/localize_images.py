#!/usr/bin/env python3
"""Download the Medium-hosted images and rewrite the posts to use local copies.

Leaving the images on Medium's CDN would keep the migrated blog dependent on
the platform it is supposed to replace. Files land in static/img/blog/ and are
named after the Medium asset id, which is stable and already unique.
"""
import re
import subprocess
from pathlib import Path

SITE = Path("/Users/rener/Source/MarketSquare/robotframeworkguides/website")
BLOG = SITE / "blog"
DEST = SITE / "static" / "img" / "blog"
DEST.mkdir(parents=True, exist_ok=True)

UA = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36"
URL_RE = re.compile(r"https://(?:cdn-images-1|miro)\.medium\.com/[^\s)\"']+")

urls = sorted({
    u for f in BLOG.glob("*.md") for u in URL_RE.findall(f.read_text(encoding="utf-8"))
})
print(f"{len(urls)} eindeutige Bild-URLs")

mapping, failed = {}, []
for i, url in enumerate(urls, 1):
    # Medium asset ids look like 1*qADVMgiKaLw-YNAgRYFJmA.png and are unique.
    name = url.rstrip("/").split("/")[-1]
    if not re.search(r"\.(png|jpe?g|gif|webp|svg)$", name, re.I):
        name += ".png"
    name = re.sub(r"[^A-Za-z0-9._-]", "_", name)
    target = DEST / name
    if not target.exists():
        r = subprocess.run(
            ["curl", "-sL", "--max-time", "60", "-A", UA, "-o", str(target), url],
            capture_output=True,
        )
        if r.returncode != 0 or not target.exists() or target.stat().st_size < 100:
            failed.append(url)
            target.unlink(missing_ok=True)
            print(f"  [{i}/{len(urls)}] FEHLER {url[:80]}")
            continue
    mapping[url] = f"/img/blog/{name}"
    print(f"  [{i}/{len(urls)}] {name} ({target.stat().st_size // 1024} KB)")

changed = 0
for f in sorted(BLOG.glob("*.md")):
    text = orig = f.read_text(encoding="utf-8")
    for url, local in mapping.items():
        text = text.replace(url, local)
    if text != orig:
        f.write_text(text, encoding="utf-8")
        changed += 1

print(f"\n{len(mapping)} Bilder lokal, {changed} Posts umgeschrieben")
if failed:
    print("fehlgeschlagen:", *failed, sep="\n  ")
