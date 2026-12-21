# Review: Style Guide

## Fixes applied

All line numbers refer to the file *after* the edits (line count is unchanged — every fix was in-place on a single line).

| Line | Before | After |
|---|---|---|
| 184 | `Simple variables (scalar, list, dictionary) variables should be listed first.` | `Simple variables (scalar, list, dictionary) should be listed first.` |
| 698 | `- **Indentation** n time 4 spaces` | `- **Indentation** n times 4 spaces` |
| 800 | `keywords called from within keyword should be indented.` | `keywords called from within a keyword should be indented.` |
| 906 | `The only valid use of comments is for TODO's that should be fixed soon.` | `... is for TODOs that should be fixed soon.` |
| 911 | `- Inline comments have one indentation before the `#`` (no full stop) | `... before the `#`.` |
| 1109 | `###### Lists` (h6, sibling headings are h5) | `##### Lists` |
| 1138 | `cannot be split using line continuation character.` | `cannot be split using the line continuation character.` |
| 1158 | `###### Dictionaries` (h6) | `##### Dictionaries` |
| 1225 | `This is exception for scalars in the ...` | `This is an exception for scalars in the ...` |
| 1447 | `within python code blocks (Inline script, Evaluate keyword, python module, etc...)` | `within Python code blocks (Inline script, Evaluate keyword, Python module, etc...)` |
| 1474 | `... or the current `*** Variables ***` section` (no full stop) | `... section.` |
| 1648 | `Assume variables declared within python variable files ...` | `... within Python variable files ...` |
| 1650 | `you cannot declare python variables with a space` | `you cannot declare Python variables with a space` |
| 1667 | `As with python variables, ...` | `As with Python variables, ...` |
| 1681 | `#### Json Variable Files` (h4 — siblings `.resource`/`Python`/`Yaml Variable Files` are h5 under `#### Variable Files`) | `##### Json Variable Files` |
| 1715 | `interacting with REST API json bodies` | `interacting with REST API JSON bodies` |
| 1803 | `#### Variables with Attributes` | `#### Variables With Attributes` (Title Case as every other heading; slug `#variables-with-attributes` unchanged) |
| 1968 | `therefore, corresponding item in the next column` | `therefore, the corresponding item in the next column` |
| 1975 | `If the number of iterations or the number of test cases/tasks grow,` | `... grows,` |
| 1976 | `This will ease finding the relevant raws` | `... the relevant rows` |

Nothing inside a fenced code block was touched. The two heading-level changes (1109/1158, 1681) alter only nesting depth in the right-hand TOC; the generated slugs (`#lists`, `#dictionaries`, `#json-variable-files`) are identical before and after.

Deliberately **not** fixed (typos that live inside fenced code blocks, per the safety rule) — see SG-13.

## Restructuring plan

### Recommendation

**Keep it as one page.** This document is a *citable normative reference*, not a tutorial: its whole value model is "open `/docs/style_guide`, Ctrl-F for `Test Templates`, paste the anchor into a PR review or a Slack thread". Three properties make splitting unusually expensive here. (1) The heading names are deliberately repetitive — `Sections`, `Settings`, `Variables`, `Test Cases Or Tasks`, `Keywords` each occur 2–5 times, so Docusaurus has assigned them de-duplicated slugs (`#settings`, `#settings-1`, `#settings-2`, `#variables` … `#variables-4`). The moment those headings are distributed across separate files the counters reset and *every one of those suffixed anchors silently changes meaning* — the link still resolves (no 404, no broken-anchor error), it just lands on the wrong rule. That is the worst failure mode possible for a style guide. (2) Ctrl-F across the entire ruleset — the way people actually use it — is lost, and Docusaurus' local search is not an adequate substitute for "show me every place this guide says 4 spaces". (3) The upstream source of truth is a separate repo (`MarketSquare/robotframework-style-guide`), so a split here creates a structural divergence that every future upstream sync has to be re-mapped through.

The real problem — that 2000 lines is unwieldy — is a *navigation* problem, and it has a cheap fix that costs no anchors: the page currently has no `toc_max_heading_level` frontmatter, so the right-hand TOC shows only h2/h3 and hides ~80 h4/h5 rules. Setting `toc_max_heading_level: 4` (and `toc_min_heading_level: 2`) exposes the actual rule list in the sidebar TOC and solves most of the perceived unwieldiness for a fraction of the risk. If maintainers still want a split later, do it *only* together with an explicit anchor-mapping table and `hash`-preserving redirects — see below.

The plan below is therefore presented as the option under discussion, not as a recommended action.

### Proposed file tree

```
docs/
  style_guide/
    _category_.json          { "label": "Style Guide", "position": 5,
                               "link": { "type": "generated-index", "slug": "/style_guide" } }
    introduction.md          sidebar_position: 1   (slug: /style_guide/introduction)
    vertical_order.md        sidebar_position: 2
    vertical_spacing.md      sidebar_position: 3
    horizontal_spacing.md    sidebar_position: 4
    line_continuation.md     sidebar_position: 5
    variables.md             sidebar_position: 6
    test_templates.md        sidebar_position: 7
```

Note the `_category_.json` `link.slug` claims `/docs/style_guide` for a generated index page, so the bare URL keeps working. Deep anchors do **not** — they need the redirect plugin (below).

### Content mapping

Line ranges are post-fix (identical to pre-fix).

| Proposed file | Current headings / line range |
|---|---|
| `introduction.md` | frontmatter + `# Style Guide`, version line, `## Introduction`, `### Purpose`, `### Robocon 2022 Presentation`, `### Contributors` — lines 1–46 |
| `vertical_order.md` | `## Vertical Order` and its `### Sections`, `### Settings`, `### Variables`, `### Test Cases Or Tasks`, `### Keyword` (+ `#### Keywords - Best Practices`, `#### Keyword Organization`) — lines 48–249 |
| `vertical_spacing.md` | `## Vertical Spacing` through the end of `##### Example Resource File Vertical Spacing` — lines 251–663 |
| `horizontal_spacing.md` | `## Horizontal Spacing` (incl. `#### Separation`, `#### Indentation`, `### Generic`, `### Settings`, `### Variables`, `### Test Cases, Tasks And Keywords`, `### Comments`) — lines 665–920 |
| `line_continuation.md` | `## Line Continuation` → `### Arguments`, `### Variables` (incl. Scalars/Lists/Dictionaries, `#### Keywords Section`, `#### Test Cases Or Tasks Section`) — lines 922–1305 |
| `variables.md` | `## Variables` → `### Variable Scope And Casing` … `### Special Cases` (through `#### Variables With Attributes`) — lines 1310–1816 |
| `test_templates.md` | `## Test Templates`, `### Test Cases Or Tasks`, `### Note On Documentation And Tags` — lines 1818–end |

The stray MDX import block at lines 1307–1308 (`import Tabs …`) must be moved to the top of **every** new file that uses `<Tabs>` — i.e. all of them except possibly `introduction.md` — see SG-12.

### Inbound links that would break

Repo-internal (`grep -rn "style_guide" docs/ src/ static/ sidebars.js docusaurus.config.js`) yields exactly one:

| Source | Link | Mitigation |
|---|---|---|
| `docs/getting_started/how_to_write_rf.mdx:85` | `[Style Guide](../style_guide.md#horizontal-spacing)` | Repoint to `../style_guide/horizontal_spacing.md`. `onBrokenLinks: 'throw'` in `docusaurus.config.js` means a build failure catches this one automatically — it is the only *safe* inbound link. |

Everything else is **external** (Slack, GitHub issues, PR review comments, the upstream style-guide repo, blog posts) and cannot be grepped. The full set of currently-live anchors on `/docs/style_guide` that a split would move — all of which must be covered by redirects — is:

| Anchor group | Anchors | Mitigation |
|---|---|---|
| Top level | `#introduction`, `#purpose`, `#robocon-2022-presentation`, `#contributors`, `#special-thanks-to`, `#we-are-always-looking-for-contributors` | → `/docs/style_guide/introduction#<same>` |
| Vertical Order | `#vertical-order`, `#sections`, `#settings`, `#variables`, `#test-cases-or-tasks`, `#keyword`, `#keywords---best-practices`, `#keyword-organization` | → `/docs/style_guide/vertical_order#<same>` — **unsuffixed slugs are safe only because they are the first occurrence**; see risk below |
| Vertical Spacing | `#vertical-spacing`, `#sections-1`, `#settings-1`, `#variables-1`, `#test-cases-or-tasks-1`, `#keywords`, plus ~15 h4/h5 (`#spacing-after-sections`, `#spacing-between-keyword-calls`, `#examples`, …) | → `/docs/style_guide/vertical_spacing#…` **with the `-1` suffix stripped** (in the new file `Sections` is again the first occurrence, so its slug becomes `#sections`) |
| Horizontal Spacing | `#horizontal-spacing` (**the one anchor with a known in-repo referrer**), `#separation`, `#indentation`, `#generic`, `#line-length`, `#trailing-whitespaces`, `#settings-2`, `#variables-2`, `#test-cases-tasks-and-keywords`, `#block-indentation`, `#comments`, … | → `/docs/style_guide/horizontal_spacing#…`, suffixes stripped |
| Line Continuation | `#line-continuation`, `#arguments`, `#required-arguments`, `#optional-arguments`, `#embedded-arguments`, `#variables-3`, `#scalars`, `#lists`, `#dictionaries`, `#keywords-section`, … | → `/docs/style_guide/line_continuation#…` |
| Variables | `#variables-4`, `#variable-scope-and-casing`, `#variable-assignment-syntax`, `#spaces-or-underscores-variables`, `#variables-within-settings-section`, `#variables-section`, `#test-cases-or-tasks-2`, `#keywords-1`, `#special-cases`, `#variable-files`, `#python-variable-files`, `#json-variable-files`, `#commandline-variables`, `#environment-variables`, `#embedded-variables`, `#variables-with-attributes`, … | → `/docs/style_guide/variables#…` |
| Test Templates | `#test-templates`, `#test-cases-or-tasks-3`, `#note-on-documentation-and-tags` | → `/docs/style_guide/test_templates#…` |

Docusaurus mechanisms, in order of usefulness:

1. **`_category_.json` with `link: { type: "generated-index", slug: "/style_guide" }`** — keeps the bare `/docs/style_guide` URL alive as an index. Alternatively give one sub-page `slug: /style_guide`. This handles the URL but **not** the fragment.
2. **`@docusaurus/plugin-client-redirects`** — not currently a dependency (checked `package.json`; only `@docusaurus/core@^3.10.2`, `preset-classic`, `theme-mermaid`). Adding it requires a `package.json` change, which is outside my scope; flag it to the owner. Crucially, the plugin's `redirects`/`createRedirects` operate on **pathnames only** — the browser preserves the fragment across a client-side redirect, so `/docs/style_guide#horizontal-spacing` would land on the index page at `#horizontal-spacing`, which does not exist there. Path-only redirects therefore **cannot** fix deep anchors.
3. **The only mechanism that actually preserves deep anchors** is a small client-side hash router on the old path: keep `docs/style_guide.md` as a stub page (or a swizzled component / `src/pages/style_guide.tsx`) carrying an explicit `{ oldHash → newPath#newHash }` map built from the table above, redirecting in a `useEffect`. This is real code to write and maintain.
4. **`id:` / `slug:` frontmatter** on each sub-page to pin URLs so a later filename change does not move them again.
5. Set **`onBrokenAnchors: 'throw'`** in `docusaurus.config.js` (currently unset, so it defaults to `warn`) before starting — it turns intra-site anchor breakage into a build failure rather than a silent misdirect.

### Migration order and risks

1. **Cheap, do this regardless:** add `toc_max_heading_level: 4` to the existing page's frontmatter. *Risk: none.* This may well close the ticket on its own.
2. **Before touching anything:** set `onBrokenAnchors: 'throw'` and record the current anchor list (`grep -n "^#" docs/style_guide.md` + the de-duplication counters). *Risk: low; may surface pre-existing warnings elsewhere in the site that must be fixed first.*
3. **Get the redirect mechanism landed and proven first**, on the intact single page, before splitting. *Risk: medium — needs a `package.json` dependency and/or custom client code; if step 6 happens before this, every external anchor breaks in the interval.*
4. **Split mechanically with `git mv` + edits**, one section at a time, one commit per file, content byte-identical. *Risk: high — the fenced Robot Framework code blocks encode significant whitespace; a copy-paste or an editor that trims trailing spaces destroys the examples. Verify with `git show --stat` and a whitespace-sensitive diff of the concatenated result against the original.*
5. **Re-add the `import Tabs` / `import TabItem` lines at the top of every sub-page.** *Risk: high if forgotten — `<Tabs>` without the import renders as an unknown component and fails the MDX build (a fast failure, at least).*
6. **Fix `docs/getting_started/how_to_write_rf.mdx:85`** in the same commit as the split. *Risk: low — `onBrokenLinks: 'throw'` catches it.*
7. **Announce the anchor remap** on `#style-guide` and in the upstream `MarketSquare/robotframework-style-guide` repo. *Risk: unavoidable residual — suffixed anchors (`#settings-1`, `#variables-3`, …) pasted into years of Slack/PR history will resolve to a valid page and the wrong rule. This is the single strongest argument against the split, and no Docusaurus mechanism removes it; only the hand-written hash map in step 3 does, and only for anchors someone remembered to enumerate.*

## Findings (not fixed)

### SG-1 `Set * Variable` keywords throughout — superseded by RF 7 `VAR` syntax
- **File:** docs/style_guide.md:239, 498, 579, 1371, 1588–1593, 1607–1612, 1772–1780, 2010
- **Type:** outdated
- **Severity:** high
- **Detail:** The entire Variables chapter is built on `Set Local Variable`, `Set Test Variable`, `Set Suite Variable`, `Set Global Variable`. Robot Framework 7.0 introduced the `VAR` syntax as the recommended way to create variables in every scope (`VAR    ${x}    value    scope=SUITE`), and Robocop ships `replace-set-variable-with-var` precisely to flag the old keywords. A style guide that never mentions `VAR` is now steering readers toward the discouraged form. The guide's own header says "Version 0.10b", predating RF 7.
- **Suggested action:** Add a `VAR` section and rework the scope/casing examples to use it, keeping the `Set * Variable` forms as a legacy note. Coordinate with upstream `MarketSquare/robotframework-style-guide` first.

### SG-2 `Default Tags` recommended in one place, absent in another
- **File:** docs/style_guide.md:359, 383 (present) vs 128, 152 (absent)
- **Type:** contradiction / outdated
- **Severity:** high
- **Detail:** The Vertical **Order** section lists only `Test Tags` / `Task Tags`, but the Vertical **Spacing** examples list `Default Tags` *and* `Test Tags` together. `Default Tags` was deprecated in RF 6.0 in favour of `Test Tags` and is slated for removal; showing both side by side in an exemplary settings block is actively misleading, and the two sections disagree.
- **Suggested action:** Drop `Default Tags` from lines 359 and 383 so the spacing examples match the ordering section.

### SG-3 "Separation thus is the vertical space between tokens"
- **File:** docs/style_guide.md:673
- **Type:** wrong
- **Severity:** medium
- **Detail:** In the `## Horizontal Spacing` chapter, separation between tokens on one line is **horizontal** space. The word "vertical" is plainly a slip, but correcting it changes a definitional sentence, so it is reported rather than edited.
- **Suggested action:** `vertical space` → `horizontal space`.

### SG-4 Indentation depth rule is off by one against its own example
- **File:** docs/style_guide.md:698–713
- **Type:** contradiction
- **Severity:** medium
- **Detail:** "n never exceeds 5, hence nesting depth cannot exceed 4 steps in a keyword", but the accompanying diagram is labelled `0 1 2 3 4` — five levels with max n = 4, and the caption above it says "where n == 4". Either the prose should say "never exceeds 4" or the diagram is short one level. A reader cannot tell which limit the guide actually mandates.
- **Suggested action:** Pick one and make prose, caption and diagram agree.

### SG-5 Comment rule says one `#`, every comment example uses `##`
- **File:** docs/style_guide.md:903 vs 915–919
- **Type:** contradiction
- **Severity:** medium
- **Detail:** The rule cites Robocop `missing-space-after-comment` and asks for a space between `#` and the text; the immediately following example — and the two vertical-spacing examples at lines 501 and 582 — all use `##`. Nothing in the guide explains the doubled hash, so it reads as an unstated second convention or as an error.
- **Suggested action:** Either state the `##` convention explicitly as a rule, or normalise the examples to a single `#`.

### SG-6 "FOR LOOP and WHILE LOOP structures should be avoided in test cases" contradicts the flagship example
- **File:** docs/style_guide.md:1568 vs 502–508 / 583–589
- **Type:** contradiction
- **Severity:** medium
- **Detail:** The Variables chapter states as italicised guidance that loops should be avoided in test cases. The canonical "Example Robot File Vertical White Spacing" — the most-read example in the document — puts a nested `FOR`/`IF` directly inside the test case `A More Complex Test Case`. One of the two is wrong, or the rule needs a stated exception.
- **Suggested action:** Reconcile; probably soften the rule to "prefer moving loops into keywords" and note the example is illustrating spacing, not structure.

### SG-7 Variable-file scope: SUITE (line 1630) vs GLOBAL (line 1703)
- **File:** docs/style_guide.md:1630, 1636, 1648, 1663, 1683 vs 1703
- **Type:** contradiction
- **Severity:** medium
- **Detail:** `#### Variable Files` says to assume variables from variable files are "at minimum SUITE in scope", while `#### Commandline Variables` says "Commandline Variables **and by extension variable files** should be treated as Global Variables". Since both end in "Always UPPER CASED" the practical casing advice happens to coincide, but the stated scope rule flatly disagrees with itself. (RF's actual behaviour depends on whether the file is imported via `Variables` or given with `--variablefile`, which the guide never distinguishes.)
- **Suggested action:** Split the rule by import mechanism and state each scope once.

### SG-8 Local-variable casing rule violated by the guide's own keyword example
- **File:** docs/style_guide.md:1338, 1574 vs 1592, 1611
- **Type:** contradiction
- **Severity:** medium
- **Detail:** The casing table mandates lower case for LOCAL variables, yet `A Keyword of Variables` writes `${GLOBAL VARIABLE}    Create List    …` — a plain assignment, which creates a *local* variable with an upper-cased name — before `Set Global Variable    ${GLOBAL VARIABLE}` promotes it. The example is technically correct RF but demonstrates the opposite of the rule stated two paragraphs earlier, with no note explaining the exception.
- **Suggested action:** Add a sentence explaining the promote-then-name pattern, or restructure the example.

### SG-9 `${I AM A VARIABLE}` example description is imprecise about scope
- **File:** docs/style_guide.md:1360–1371
- **Type:** misleading
- **Severity:** low
- **Detail:** `[Documentation]    The SUITE variable is overwritten by an argument then TEST scoped variable of same name.` A keyword argument does not overwrite a suite variable, it shadows it locally; and `Set Test Variable` creates a test-scoped variable that takes priority over the suite one for the rest of the test — the suite variable itself is untouched and reappears in the next test. The example is a genuinely subtle piece of RF semantics and the one-line documentation string gets it wrong.
- **Suggested action:** Reword the `[Documentation]` to say "shadowed" and add a note that the suite variable is restored in the following test.

### SG-10 `[Argument]` instead of `[Arguments]` in two examples
- **File:** docs/style_guide.md:1453, 1460
- **Type:** wrong
- **Severity:** medium
- **Detail:** Both `Python Syntax With Underscores` and `Python Inline Syntax With Underscores` use `[Argument]    ${argument variable}`. `[Argument]` is not a valid Robot Framework setting; these snippets do not run. Inside fenced code blocks, so left untouched under the safety rule.
- **Suggested action:** `[Argument]` → `[Arguments]` in both blocks.

### SG-11 Examples violate the guide's own 4-space separation rule
- **File:** docs/style_guide.md:189–190, 832, 1358, 1363, 1390–1391, 1404–1405, 1736–1738, 1748–1750, 1772–1780
- **Type:** contradiction
- **Severity:** low
- **Detail:** Line 667 mandates 4-space separation and 4-space indentation. The Variables-order example (189–190) uses 2 spaces; `RETURN  some string` (832) uses 2; `Should Be Equal     …` (1358) uses 5; the Variable Assignment Syntax tabs (1390–1391, 1404–1405) and the JSON-body keywords (1736–1738, 1748–1750) indent keyword bodies by 2 spaces; the Embedded Variables tabs mix 2- and 4-space separators on adjacent lines. A style guide whose examples do not satisfy the style guide undercuts the whole document. All are inside code blocks, so untouched.
- **Suggested action:** Run the examples through Robocop's formatter (`NormalizeSeparators`) as a one-off, reviewing each change — but note that some blocks intentionally show wrong spacing (1417–1426), so this cannot be blanket-automated.

### SG-12 MDX `import` statements sit in the middle of the document
- **File:** docs/style_guide.md:1307–1308
- **Type:** question
- **Severity:** low
- **Detail:** `import Tabs from '@theme/Tabs';` / `import TabItem from '@theme/TabItem';` appear at line 1307, roughly 1250 lines *after* the first `<Tabs>` usage at line 60. MDX hoists imports so it currently builds, but it is fragile: it depends on Docusaurus continuing to process `.md` as MDX (`markdown.format` is not pinned in `docusaurus.config.js`, and the config sets `future.v4: true`), and it is a trap for any restructuring (see the migration plan). It also renders as stray text if the file is ever viewed with a plain CommonMark renderer, e.g. on GitHub.
- **Suggested action:** Move both imports to the top of the file, immediately after the frontmatter. Consider renaming the file to `.mdx`.

### SG-13 Typos inside fenced code blocks
- **File:** docs/style_guide.md:1930
- **Type:** wrong
- **Severity:** low
- **Detail:** `Documentation    Eeach test case using different template.` — "Eeach". Untouched under the code-block safety rule, but it is visible prose in a rendered example.
- **Suggested action:** Fix "Eeach" → "Each"; the surrounding whitespace must not be disturbed.

### SG-14 Broken doc link: trailing period inside the URL
- **File:** docs/style_guide.md:1224
- **Type:** wrong
- **Severity:** low
- **Detail:** `[Catenate](http://robotframework.org/robotframework/latest/libraries/BuiltIn.html#Catenate.)` — the anchor is `#Catenate.` with a trailing dot, which does not exist; the link lands at the top of a very long BuiltIn page instead of at the keyword. It is also the only `http://` (not `https://`) link in the file. Left alone because the instructions forbid changing URLs.
- **Suggested action:** `https://robotframework.org/robotframework/latest/libraries/BuiltIn.html#Catenate`.

### SG-15 Inconsistent `=` usage between the two multiple-assignment examples
- **File:** docs/style_guide.md:1290 vs 1298
- **Type:** contradiction
- **Severity:** low
- **Detail:** The single-line form writes `${SCALAR1}    ${SCALAR2}    ${SCALAR3}=    Set Variable    …` (with the assignment mark) and the split form writes the same three variables with no `=`. The section is about line continuation, not about `=`, so the inconsistency reads as accidental — and it sits three sections away from `### Variable Assignment Syntax`, which insists that if you use `=` you use it consistently and with exactly one preceding space (line 1411).
- **Suggested action:** Make both examples use the same assignment style.

### SG-16 Vertical White Space "definition list" does not render
- **File:** docs/style_guide.md:258–259
- **Type:** misleading
- **Severity:** low
- **Detail:** Inside the `:::note` admonition, `- Vertical White Space` followed by a line starting `: Any line that contains no characters.` uses definition-list syntax, which is not supported by Docusaurus' Markdown pipeline. It renders as the single run-on bullet "Vertical White Space : Any line that contains no characters." rather than as a term/definition pair. Cosmetic but it is the definition of a term the rest of the chapter depends on.
- **Suggested action:** Rewrite as `- **Vertical White Space**: any line that contains no characters.`

### SG-17 `Keyword` / `Keywords` heading and `[Setup]` ordering
- **File:** docs/style_guide.md:215 (`### Keyword`) vs 423 (`### Keywords`); 205–206, 226
- **Type:** question
- **Severity:** low
- **Detail:** Two things. (a) The Vertical Order chapter heads its keyword section `Keyword` (singular) while every parallel heading elsewhere is plural (`### Keywords`), producing the asymmetric anchors `#keyword` and `#keywords`. (b) The recommended Test Case order puts `[Setup]` *before* `[Template]`; the keyword order lists `[Setup]` after `[Timeout]`. Keyword-level `[Setup]` is a Robot Framework 7.0 addition, which is fine, but the guide never says so and a reader on RF 6 will get a parse error following the keyword template at 219–229.
- **Suggested action:** Rename the heading to `Keywords`; add a "(RF 7.0+)" note on keyword `[Setup]`.

### SG-18 Stated version and provenance are stale
- **File:** docs/style_guide.md:7, 18
- **Type:** outdated
- **Severity:** low
- **Detail:** "Version 0.10b" with no date, and the only embedded media is the Robocon **2022** presentation. Given SG-1 and SG-2 the content is at least two Robot Framework majors behind. There is no indication to the reader of which RF version the guide targets, which matters a lot for a document whose whole purpose is normative.
- **Suggested action:** Add "Applies to Robot Framework X.Y and later" near the top and sync the version marker with the upstream repo.

### SG-19 Sentence fragments / garbled prose that cannot be fixed without rephrasing
- **File:** docs/style_guide.md:1320–1321, 1436, 1620–1621, 1566
- **Type:** misleading
- **Severity:** low
- **Detail:** Four passages are ungrammatical in ways that obscure the rule, but repairing them means rewriting, which is out of scope:
  - 1320–1321: "If your project participants are less technical, more syntactic sugar may be necessary than if a project is managed mostly by more technical roles (developers, devops, etc...) then more code-like syntax might be better." — two sentences fused; the `than`/`then` construction has no grammatical resolution.
  - 1436: "Since Robot Framework treats spaces and underscores the same and in most cases not even necessary, each of these variable names is the same" — "in most cases not even necessary" has no subject. (The underlying fact is right: RF ignores spaces, underscores and case in variable names.)
  - 1620–1621: "If setting Suite and Global Variables within keywords from resource files." — a bare subordinate clause with no main clause; the intended rule is unrecoverable from the text.
  - 1566: "The occasional exception would be if there are FOR LOOP or WHILE LOOP structures, then in those cases it would be acceptable." — comma splice, and "acceptable" has no antecedent (acceptable to use lower case, presumably).
- **Suggested action:** Rewrite each in a content PR.

### SG-20 "Avoid using comments" is stronger than the guide's own following paragraph
- **File:** docs/style_guide.md:905–911
- **Type:** contradiction
- **Severity:** low
- **Detail:** "Avoid using comments; instead, make your code self-explanatory or use the `[Documentation]`. The only valid use of comments is for TODOs that should be fixed soon." — then three lines later, "If you use comments: comments should be aligned with the block they belong to…". Declaring all non-TODO comments invalid and then specifying their formatting is self-undercutting, and the absolute claim is not supported by the RF User Guide or Robocop.
- **Suggested action:** Soften to "prefer self-explanatory code and `[Documentation]` over comments", removing the "only valid use" absolute.

## Notes on content quality

The guide's strongest material is its examples: the annotated ①–⑨ whitespace walkthrough (lines 441–661) and the four templated-test variants (lines 1840–1964) are genuinely excellent teaching devices that would be hard to improve. The Robocop cross-references throughout are a real asset — they turn opinions into enforceable rules — and they are consistently linked to `robocop.dev/stable`, so they should stay current on their own.

The weaknesses cluster in two places. First, **currency**: the document is anchored to a pre-RF-7 world (SG-1, SG-2, SG-17, SG-18). For a normative style guide, silently recommending `Set Suite Variable` over `VAR` and printing `Default Tags` in an exemplary settings block are the most damaging defects in the file. Second, **internal consistency**: the same rules are restated in several chapters (`Sections`/`Settings`/`Variables`/`Test Cases Or Tasks`/`Keywords` each recur under Vertical Order, Vertical Spacing, Horizontal Spacing, Line Continuation and Variables) and the restatements have drifted apart (SG-2, SG-5, SG-6, SG-7, SG-11). The repetitive heading scheme that makes the document navigable is exactly what makes the drift hard to spot — and, per the restructuring analysis, exactly what makes splitting the page hazardous.

Uniquely for this repo, the page is a *downstream copy* of `MarketSquare/robotframework-style-guide`. Every substantive finding above should be raised there first; fixing them only here would make the two diverge, and the guide explicitly points readers at the upstream repo for issues (line 41).
