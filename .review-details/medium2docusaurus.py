#!/usr/bin/env python3
"""Convert Medium RSS items into Docusaurus blog posts.

Proof of concept: reads the saved Medium feed, converts one (or all) items to
Markdown via pandoc and writes them as `blog/YYYY-MM-DD-slug.md`.
"""
import html
import re
import subprocess
import sys
from datetime import datetime
from email.utils import parsedate_to_datetime
from pathlib import Path

SCRATCH = Path(__file__).parent
FEED = SCRATCH / "medium.xml"
BLOG = Path("/Users/rener/Source/MarketSquare/robotframeworkguides/website/blog")


def cdata(pattern, text, flags=0):
    m = re.search(pattern, text, flags)
    return m.group(1) if m else ""


def slug_from_link(link):
    """Medium link -> slug without the trailing hash id."""
    tail = link.rstrip("/").split("/")[-1].split("?")[0]
    return re.sub(r"-[0-9a-f]{8,}$", "", tail)


def normalize_medium_html(h):
    """Undo Medium styling habits that produce unparseable Markdown.

    Medium italicises whole intro paragraphs and nests <strong> inside that
    <em>. pandoc then emits runs like `***Name****,` — four asterisks, which no
    Markdown parser can resolve, so the literal `*` leak into the page. The
    outer italics are decoration, not meaning, so drop them.
    """
    h = re.sub(r"<strong><em>(.*?)</em></strong>", r"<strong>\1</strong>", h, flags=re.S)
    h = re.sub(r"<em><strong>(.*?)</strong></em>", r"<strong>\1</strong>", h, flags=re.S)

    def unwrap(m):
        tag, inner = m.group(1), m.group(2)
        if "<strong>" in inner and inner.lstrip().startswith("<em>"):
            inner = inner.replace("<em>", "").replace("</em>", "")
        return f"<{tag}>{inner}</{tag}>"

    return re.sub(r"<(blockquote|p)>(.*?)</\1>", unwrap, h, flags=re.S)


def to_markdown(html_content):
    # Medium appends a 1x1 tracking beacon to every RSS item. Drop it before
    # conversion so it never reaches the migrated site.
    html_content = re.sub(
        r'<img[^>]*medium\.com/_/stat[^>]*>', "", html_content, flags=re.I
    )
    html_content = normalize_medium_html(html_content)
    out = subprocess.run(
        ["pandoc", "--from=html", "--to=gfm-raw_html", "--wrap=none"],
        input=html_content, capture_output=True, text=True, check=True,
    )
    md = out.stdout
    md = re.sub(r"!\[\]\(https://medium\.com/_/stat[^)]*\)", "", md)
    md = re.sub(r"\n{3,}", "\n\n", md)
    return mdx_safe(md.strip())


def mdx_safe(md):
    """Docusaurus 3 parses .md as MDX, which chokes on constructs CommonMark allows.

    Fixes only what actually breaks the build, and never inside fenced code.
    """
    out, in_fence = [], False
    for line in md.split("\n"):
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            out.append(line)
            continue
        if not in_fence:
            # <https://example.com> autolinks parse as JSX tags -> real links
            line = re.sub(r"<((?:https?|mailto):[^>\s]+)>", r"[\1](\1)", line)
            # Bare < that cannot start a tag would be read as JSX
            line = re.sub(r"<(?![/a-zA-Z!])", "&lt;", line)
            # Braces are JSX expression delimiters
            line = line.replace("{", "\\{").replace("}", "\\}")
            line = line.replace("\\{/* truncate */\\}", "{/* truncate */}")
        out.append(line)
    return "\n".join(out)


def yaml_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def convert(item):
    title = html.unescape(cdata(r"<title><!\[CDATA\[(.*?)\]\]></title>", item, re.S))
    link = cdata(r"<link>(.*?)</link>", item).split("?")[0]
    pub = parsedate_to_datetime(cdata(r"<pubDate>(.*?)</pubDate>", item))
    tags = re.findall(r"<category><!\[CDATA\[(.*?)\]\]></category>", item)
    content = cdata(r"<content:encoded><!\[CDATA\[(.*?)\]\]></content:encoded>", item, re.S)

    body = to_markdown(content)

    # First paragraph becomes the teaser above the fold.
    parts = body.split("\n\n")
    cut = 1
    for i, p in enumerate(parts[:4]):
        if len(p.strip()) > 120:
            cut = i + 1
            break
    # Docusaurus 3 parses .md as MDX, so the truncate marker must be an MDX
    # comment — an HTML comment fails the build.
    body = "\n\n".join(parts[:cut]) + "\n\n{/* truncate */}\n\n" + "\n\n".join(parts[cut:])

    slug = slug_from_link(link)
    front = [
        "---",
        f"title: {yaml_str(title)}",
        f"date: {pub.date().isoformat()}",
        "authors: [robotframework]",
        f"tags: [{', '.join(tags)}]" if tags else "tags: []",
        f"slug: {slug}",
        "# Original: keeps search engines pointing at the canonical source until",
        "# the Medium post is redirected or removed.",
        f"# medium_url: {link}",
        "---",
        "",
    ]
    path = BLOG / f"{pub.date().isoformat()}-{slug}.md"
    path.write_text("\n".join(front) + body + "\n", encoding="utf-8")
    return path, title, len(body)


def main():
    items = re.findall(r"<item>(.*?)</item>", FEED.read_text(encoding="utf-8"), re.S)
    limit = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    for item in items[:limit]:
        path, title, size = convert(item)
        print(f"{path.name}  ({size} chars)  <- {title[:60]}")


if __name__ == "__main__":
    main()
