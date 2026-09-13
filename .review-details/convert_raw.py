#!/usr/bin/env python3
"""Convert the scraped Medium posts (medium_raw/*.json) into blog posts.

Shares the Markdown/MDX pipeline with medium2docusaurus.py; this module only
adds the cleanup that scraped pages need and the RSS feed does not.
"""
import json
import re
from datetime import datetime
from pathlib import Path

from medium2docusaurus import BLOG, to_markdown, yaml_str

RAW = Path(__file__).parent / "medium_raw"

# Medium page furniture that is not part of the article.
CHROME = [
    "Press enter or click to view image in full size",
    "Listen",
    "Share",
]


def strip_chrome(html):
    """Drop the header block (tag chips, byline, action buttons) and captions."""
    # Everything before the Share button is Medium UI, not content.
    m = re.search(r"<p>Share</p>", html)
    if m:
        html = html[m.end():]
    else:
        m = re.search(r"</h1>", html)
        if m:
            html = html[m.end():]
    for junk in CHROME:
        html = html.replace(junk, "")
    # The byline/avatar link and the reading-time line survive as loose text.
    html = re.sub(r"<a href=\"/@RobotFramework\">.*?</a>", "", html, flags=re.S)
    html = re.sub(r"\d+ min read·[A-Z][a-z]{2} \d{1,2}, \d{4}", "", html)
    html = re.sub(r"<p>\s*--\s*</p>", "", html)
    html = re.sub(r"<figure>\s*</figure>", "", html)
    html = re.sub(r"<p>\s*</p>", "", html)
    return html.strip()


def main():
    written = []
    for f in sorted(RAW.glob("*.json")):
        if f.stem.startswith("probe"):
            continue
        d = json.loads(f.read_text(encoding="utf-8"))
        if not d.get("html"):
            print(f"!! leer: {d['slug']}")
            continue
        date = datetime.strptime(d["date"], "%b %d, %Y").date()
        body = to_markdown(strip_chrome(d["html"]))

        parts = [p for p in body.split("\n\n") if p.strip()]
        cut = 1
        for i, p in enumerate(parts[:4]):
            if len(p.strip()) > 120:
                cut = i + 1
                break
        body = "\n\n".join(parts[:cut]) + "\n\n{/* truncate */}\n\n" + "\n\n".join(parts[cut:])

        slug = re.sub(r"-[0-9a-f]{8,}$", "", d["slug"])
        front = [
            "---",
            f"title: {yaml_str(d['title'])}",
            f"date: {date.isoformat()}",
            "authors: [robotframework]",
            f"tags: [{', '.join(d['tags'])}]" if d["tags"] else "tags: []",
            f"slug: {slug}",
            f"# medium_url: https://medium.com/@RobotFramework/{d['slug']}",
            "---",
            "",
        ]
        path = BLOG / f"{date.isoformat()}-{slug}.md"
        path.write_text("\n".join(front) + body + "\n", encoding="utf-8")
        written.append(path.name)
        print(f"{path.name}  ({len(body)} chars)")
    print(f"\n{len(written)} Posts geschrieben")


if __name__ == "__main__":
    main()
