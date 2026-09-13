#!/usr/bin/env python3
"""Set the `authors:` field of each migrated blog post.

Derived by reading every post's opening blockquote and closing signature:
Medium carried authorship in prose only, never in metadata, so this mapping is
the manual reading of those 23 posts.
"""
import re
from pathlib import Path

BLOG = Path("/Users/rener/Source/MarketSquare/robotframeworkguides/website/blog")

# post slug prefix -> author keys, in credit order
AUTHORS = {
    "2022-06-16-robocon-2022-epilogue": ["miikka"],
    "2022-07-27-robot-framework-foundation": ["miikka"],
    "2022-09-02-robot-framework-use-case-testing-what-goes-up-and-down": ["miikka"],
    # "The original authors of the text are Tatu Kairi and Eero Laine." (Eficode)
    "2022-10-19-robot-framework-dependency-management": ["tatu", "eero", "miikka"],
    "2022-11-18-robot-framework-transformation-journey": ["miikka"],
    "2022-12-16-robot-framework-use-case-testing-payments-cards": ["miikka"],
    "2023-01-31-robot-framework-use-case-save-me-chatbot-the-legacy-system-is-killing-me": ["miikka"],
    "2023-02-21-robocon-2023-intermission": ["miikka"],
    "2023-06-12-robocon-2023-is-dead-long-live-robocon-2024": ["miikka"],
    # pure guest post, signed by the two authors only
    "2024-01-15-mobile-app-testing-a-war-story": ["felix", "christoph"],
    "2024-01-22-the-epic-saga-of-robocons-inception": ["miikka"],
    "2024-04-16-spring-into-action-with-the-robot-framework-foundation": ["miikka"],
    # Franz wrote the body, Miikka the intro/outro
    "2025-01-27-robotframework-construct": ["franz", "miikka"],
    "2025-03-27-robocon-2025-recap-helsinki-online-a-whole-lot-of-community": ["miikka"],
    "2025-07-10-the-foundation-behind-the-framework": ["miikka"],
    "2025-10-09-robot-framework-test-distribution": ["franz", "miikka"],
    "2025-12-12-robocon-2026-where-the-robot-framework-community-comes-together": ["miikka"],
    "2025-12-22-exploring-new-horizons-using-robot-framework-in-aerospace-and-galileo-projects": ["jose"],
    "2025-12-29-integrating-ai-into-your-robot-framework-strategy-what-to-expect-at-robocon-2026": ["krzysztof"],
    "2026-01-23-beyond-the-core-a-deep-dive-into-the-robocon-2026-ecosystem-talks": ["krzysztof"],
    "2026-02-19-the-aurora-hasnt-faded-yet-why-join-robocon-2026-online": ["krzysztof"],
    "2026-02-23-and-now-for-something-completely-different-the-robocon-2026-watch-parties": ["krzysztof"],
    "2026-06-08-robot-framework-use-case-system-level-validation-of-an-embedded-passenger-counting-sensor": ["bjorn"],
}


def main():
    missing = []
    for stem, keys in AUTHORS.items():
        path = BLOG / f"{stem}.md"
        if not path.exists():
            missing.append(stem)
            continue
        text = path.read_text(encoding="utf-8")
        new = re.sub(
            r"^authors: \[.*?\]$",
            f"authors: [{', '.join(keys)}]",
            text,
            count=1,
            flags=re.M,
        )
        if new != text:
            path.write_text(new, encoding="utf-8")
            print(f"{', '.join(keys):<28} {stem[:60]}")
    unmapped = {p.stem for p in BLOG.glob("*.md")} - set(AUTHORS)
    if missing:
        print("\nnicht gefunden:", *missing, sep="\n  ")
    if unmapped:
        print("\nohne Zuordnung:", *sorted(unmapped), sep="\n  ")


if __name__ == "__main__":
    main()
