#!/usr/bin/env python3
"""Rewrite Medium-internal links in the migrated posts.

Three classes of link arrive from Medium:
  1. links to other posts we migrated  -> point at the local /blog/<slug>
  2. links to Medium tag pages         -> drop the link, keep the text
  3. anything else site-relative       -> make absolute to medium.com
Without (1) the migration would keep sending readers back to Medium; without
(3) Docusaurus resolves them as local paths and fails the build.
"""
import re
from pathlib import Path

BLOG = Path("/Users/rener/Source/MarketSquare/robotframeworkguides/website/blog")

# medium slug (with hash) -> local blog slug
slug_map = {}
for f in BLOG.glob("*.md"):
    text = f.read_text(encoding="utf-8")
    m = re.search(r"# medium_url: https://medium\.com/@RobotFramework/(\S+)", text)
    s = re.search(r"^slug: (\S+)$", text, re.M)
    if m and s:
        slug_map[m.group(1)] = s.group(1)

changed = 0
for f in sorted(BLOG.glob("*.md")):
    text = orig = f.read_text(encoding="utf-8")

    # 1. cross-links between migrated posts
    for medium_slug, local in slug_map.items():
        for prefix in ("https://medium.com/@RobotFramework/", "/@RobotFramework/"):
            text = text.replace(f"]({prefix}{medium_slug})", f"](/blog/{local})")

    # 2. tag pages carry no meaning off Medium
    text = re.sub(r"\[([^\]]*)\]\(/tag/[^)]*\)", r"\1", text)

    # 3. remaining site-relative links belong to medium.com
    text = re.sub(r"\]\((/(?!blog/)[^)]*)\)", r"](https://medium.com\1)", text)

    if text != orig:
        f.write_text(text, encoding="utf-8")
        changed += 1

print(f"{len(slug_map)} Posts im Slug-Index, {changed} Dateien angepasst")
leftovers = sorted({
    m for f in BLOG.glob("*.md")
    for m in re.findall(r"\]\((/[^)]*)\)", f.read_text(encoding="utf-8"))
    if not m.startswith("/blog/")
})
print("verbleibende relative Links:", leftovers or "keine")
