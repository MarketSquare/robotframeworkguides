# Contributing to Robot Framework Guides

Thanks for helping. The guides at [docs.robotframework.org](https://docs.robotframework.org/docs) are written by the community, and fixes, new pages and new examples are all welcome.

This file explains how to contribute and what fits in the guides.
Questions before you start? Ask in an [issue](https://github.com/MarketSquare/robotframeworkguides/issues) or on the [Robot Framework Slack](https://slack.robotframework.org/).

## What to contribute

- **Fixes.** Typos, broken links, outdated versions, examples that no longer run. Open a pull request straight away; no issue needed.
- **New pages or sections.** Open an issue first, or comment on an existing one, so we can agree on scope and place in the sidebar before you write a lot.
- **Tools and libraries.** A page about a reporting tool, a listener, a widely used library and so on. See [Libraries](#libraries) and [Tools and services](#tools-and-services) for what fits and how.

## Guides or User Guide?

The names are similar, but these are different things. The certification syllabus is a third:

- The **[User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html)** (will be replaced by the [Robot Framework Manual](https://pekkaklarck.github.io/manual/latest/), now available as a test version) is the technical reference for Robot Framework itself: syntax, settings, command line options and APIs.
- The **[RFCP Syllabus](https://robotframework.org/robotframework-RFCP-syllabus)** defines the learning objectives and scope of the Robot Framework certification.
- The **Guides** (this repository) help readers get something done with Robot Framework and its ecosystem. They explain which approach to choose and why, and show libraries and tools working together.

Ask what the reader wants to know. "What does this do, and which options does it have?" belongs in the User Guide / Manual. "How do I solve this, and what works well?" belongs in the Guides.

| Content | Where it belongs |
| --- | --- |
| All options of `FOR` loops | User Guide / Manual |
| When to use a loop in a test, and when a template is clearer | Guides |
| The listener interface and its methods | User Guide / Manual |
| Building a listener that reports results to another system | Guides |
| Running tests in a CI system, or choosing a library for API testing | Guides |
| The keywords of a library | That library's own keyword documentation |

A guide can explain a core feature briefly when readers need it to follow along. Link to the User Guide for the full details instead of repeating them.

To improve the User Guide, follow the [contribution guidelines of Robot Framework](https://github.com/robotframework/robotframework/blob/master/CONTRIBUTING.rst). To help with the new Manual, see its [repository](https://github.com/pekkaklarck/manual). Not sure where your idea fits? Ask in an [issue](https://github.com/MarketSquare/robotframeworkguides/issues) here.

## Your first pull request

### Small fix: edit on GitHub

For a typo or a one-line change you don't need to install anything.

1. Open the page on [docs.robotframework.org](https://docs.robotframework.org/docs) and click **Edit this page** at the bottom.
2. GitHub opens the source file. If you're not a member of the project, GitHub offers to fork the repository for you: accept.
3. Make the change, choose **Propose changes**, and open the pull request.

### Larger change: work locally

You need [Git](https://git-scm.com/), [Node.js](https://nodejs.org/) 20 or newer (the build runs on Node 22), and for code examples Python with Robot Framework.

1. [Fork](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/fork-a-repo) the repository on GitHub and clone your fork.
2. Create a branch for your change, for example `git switch -c docs/reporting-with-tool-x`.
3. Go to the `website/` folder and run `npm install`.
4. Run `npm start` and open [localhost:3000](http://localhost:3000). Pages reload as you save.
5. Before you push, run `npm run build`. It fails on broken links between pages and on errors in `.mdx` files.
6. Commit, push the branch to your fork, and open a pull request against `main`. Fill in the checklist in the pull request description.

Only commit source files. The build output in `website/build/` is never committed: GitHub Actions builds every pull request as a check, and deploys the site after a merge to `main`.

## Where things live

| What | Where |
| --- | --- |
| Pages | `website/docs/`, one folder per sidebar section. Pages are Markdown (`.md`) or MDX (`.mdx`, Markdown that can use React components). |
| Sidebar label of a folder | `_category_.json` in that folder |
| Title of a page | The front matter at the top of the page, see [Front matter](#front-matter) |
| Order of pages and folders | The number prefix of the file or folder name, see [Where a page appears in the sidebar](#where-a-page-appears-in-the-sidebar) |
| Images and other static files | `website/static/`, served from `/` |
| Code examples shown in a page | `website/static/code-examples/`, one folder per topic |
| Examples for the interactive playground | `code-examples/` in the repository root. You only need this for the playground; a page example doesn't need an entry here. |

### Front matter

Every page starts with front matter:

```yaml
---
sidebar_label: How to contribute
title: How to contribute
description: How to set up this site locally, what belongs in these Guides, and the editorial rules a new page must follow.
tags: [contributing]
content_type: how-to
status: current
applicable_versions: version-independent
---
```

| Field | What it is for |
|---|---|
| `sidebar_label` | The short label in the sidebar. Only needed when the `title` is too long to sit there comfortably. |
| `title` | The page heading and the browser tab title. Can be left out if the page body already starts with its own `#` heading. |
| `description` | One sentence, shown in search results and link previews. Say what the page helps the reader do, not that it exists. |
| `tags` | Topic tags as a list, lowercase, e.g. `[ide, getting-started]`. These generate the tag index pages. |
| `content_type` | The page's purpose, see [Four purposes](#four-purposes-and-which-ones-are-ours): `tutorial`, `how-to`, `explanation` or `reference`. |
| `status` | `current`, `draft` or `deprecated`. `draft` says out loud that a page is knowingly incomplete. |
| `applicable_versions` | `version-independent`, or a sentence naming the versions the page was written and verified against — quote the value if it contains a colon. |

Do **not** add `sidebar_position`; see [Where a page appears in the sidebar](#where-a-page-appears-in-the-sidebar).

### Where a page appears in the sidebar

The sidebar is generated from the folder tree. **Order comes from number
prefixes** on file and folder names, in steps of ten:

```
docs/
├── 010-start-here/
│   ├── _category_.json          ← the section's label
│   ├── 10-what-is-robot-framework.mdx
│   ├── 20-install.mdx
│   └── 40-editors/
│       ├── _category_.json
│       ├── index.mdx            ← opens when the category label is clicked
│       └── 10-vscode.mdx
└── 020-authoring/
```

Section folders are zero-padded to three digits so they sort the same way in a
file explorer as they do in the sidebar — without the padding, `100-about`
would sort before `20-authoring`. Files inside a section use two digits.

Docusaurus strips the prefix from the id, title, label and **URL**, so
`010-start-here/20-install.mdx` is served at `/docs/start-here/install`.
Renumbering a page never changes its URL.

What that means in practice:

- **Adding a page inside an existing section** — name it with the prefix that
  puts it where you want it. Steps of ten leave room to slot a page between two
  others without renumbering anything.
- **Adding a whole new section** — create a numbered folder with a
  `_category_.json` giving its `label`, and think about where in the reader's
  journey it belongs.
- **Reordering** — rename the files. The order is then visible in the file tree
  and in the pull request's file list, without opening anything.

Three rules keep this from breaking:

- **Never put `sidebar_position` in frontmatter.** It silently overrides the
  number prefix, which makes the file tree lie about the order. The one
  exception is `docs/index.mdx`, explained below.
- **Never put `position` in a `_category_.json`.** Same reason — it overrides
  the folder's prefix. `_category_.json` is for the `label` only.
- **A folder's landing page must be named `index.md(x)`.** Docusaurus also
  accepts a file named after its folder, but that check uses the *raw* folder
  name, so `30-ci/ci.mdx` would stop being the category index and move to
  `/docs/ci-and-containers/ci/ci`. `index.mdx` is prefix-proof.

`docs/index.mdx` is the one file that keeps `sidebar_position: 0`: its URL
`/docs/` depends on the file being literally named `index`, so it cannot carry a
prefix.

## Writing guidelines

- **Write for the reader who is stuck.** Explain why, not only how. Show the smallest example that works, then build on it.
- **Use current versions.** Current Robot Framework syntax (for example `VAR`, `IF`, `FOR`), a supported Python version, and current library keywords.
- **Follow the [Robot Framework style guide](https://docs.robotframework.org/docs/building-a-project/style-guide)** in code examples.
- **Link, don't copy.** Link to a library's own keyword documentation instead of repeating it.
- **Keep it neutral.** The guides teach Robot Framework, not a product. See [Tools and services](#tools-and-services).

### Four purposes, and which ones are ours

Documentation serves four distinct purposes, and mixing them in one page is the
most common reason a page is hard to read:

| Purpose | The reader wants | Written here? |
|---|---|---|
| **Tutorial** | To learn through a guided experience | ✅ |
| **How-to guide** | To achieve a specific goal | ✅ |
| **Explanation** | To understand a concept or a trade-off | ✅ |
| **Reference** | To look up precise details | ❌ — link to the User Guide or the library's own docs |

Every page records which of the four it is, in its `content_type` frontmatter
field — `tutorial`, `how-to`, `explanation` or `reference`. See
[Front matter](#front-matter) for the full frontmatter block.

This is also how to judge whether a page duplicates something. **Overlapping
subject matter is fine; overlapping purpose is not.** A walkthrough on organising
shared keywords into resource files is a how-to, and it keeps its value even
though the User Guide documents the import rules — that is reference, this is
teaching. So: cut repeated *reference*, keep the *teaching*.

### Write for automation, not only for testing

Robot Framework is used for testing, for RPA and for other automation. Topics
like organising a project, managing dependencies, running things in parallel or
reading results apply to all of them equally.

Prefer test-agnostic wording wherever the content is not actually test-specific.
A reader automating a business process should not have to look under a heading
called "tests" to find the answer that applies to them.

### Every page is someone's first page

Readers arrive from Google, from a Slack link or from another site — not
necessarily through the home page or in the order you imagined. So each page
should make clear:

1. **Who it is for.**
2. **What it helps them do or understand.**
3. **How it connects** to the neighbouring pages and to the other two resources.

That means naming any knowledge *and* setup a page assumes, and linking onward
for it — without re-explaining every underlying concept. A tutorial may
deliberately be part of a sequence; if so, say which part, and what comes
before it.

### Code examples

Every `.robot` example you add or change must run. `npm run build` doesn't run them, so run them yourself:

```bash
pip install robotframework robotframework-requests   # plus the libraries your example uses
robot path/to/example.robot
```

Put an example longer than a few lines in `website/static/code-examples/<topic>/` and include it in an `.mdx` page. The page then shows the file and offers it for download, and both stay the same:

```mdx
import CodeBlock from '@theme/CodeBlock';
import Source from '!!raw-loader!/code-examples/<topic>/example.robot';

Download the example from [here](/code-examples/<topic>/example.robot).

<CodeBlock language="robotframework">{Source}</CodeBlock>
```

If the example needs setup beyond `pip install`, such as `rfbrowser init` for Browser library, say so on the page.

Some examples can't run for everyone, because they need a device or an app that readers don't have, as in mobile testing. Those are the exception, and only fine when there is no practical alternative, such as a public demo app or practice API:

- Check them with `robot --dryrun`. This finds missing keywords and wrong arguments, but doesn't show that the example works.
- Say on the page what the example needs, and that it can't be run as it is.
- Say in the pull request what you did and didn't run, and on which device or platform.

This exception is not for examples that need a paid account or licence, see [Commercial tools and services](#commercial-tools-and-services).

## Tools and services

### What the guides cover

The guides are about Robot Framework and its ecosystem: libraries, listeners, reporting tools, editor plugins and other tools built for Robot Framework.

A page about another tool, such as Docker or a CI server, is welcome when it is about how to use Robot Framework with that tool: what the reader gains, how to set it up for Robot Framework, and a working example. A page that explains how a tool works, without making clear why and how it works with Robot Framework, doesn't belong in the guides. Write that on the tool's own site and link to it from a short mention where readers need it.

What decides is the content, not who makes the tool. A page on running Robot Framework in Docker teaches something every reader can use for free. A page whose main purpose is to present one product becomes a Commercial tooling entry instead.

### Open source tools

Open source tools from the Robot Framework ecosystem are always welcome in the guides. For libraries, see [Libraries](#libraries) below for where they fit.

That includes tools whose authors or employers offer paid support or services around them, as long as the tool itself is open source.

For a tool with a free edition and a paid edition, look at what the content needs. If everything works with the free, open source edition, treat it as an open source tool. If the content needs the paid edition, treat it as a commercial tool.

### Libraries

There are hundreds of Robot Framework libraries, and the guides can't cover them all. We use three levels:

1. **Every library: [awesome-robotframework](https://github.com/MarketSquare/awesome-robotframework).** This is the catalogue of the ecosystem. Add your library there first; the guides link to it.
2. **Mentioned in a guide.** The guides about a field, such as web, mobile or API testing, discuss the libraries for that field when they help readers choose. Common choices are explained; other libraries get a sentence with a link, or the guide points to awesome-robotframework.
3. **Own page and a place in the [library overview](https://docs.robotframework.org/docs/libraries/overview).** For libraries that are widely used in their field and actively maintained, where the page adds something the library's own documentation doesn't. The question we ask: should a reader who starts out in this field know this library? We decide this case by case, so open an issue before you write the page.

To add a library to the library overview, add an entry to `website/src/components/Grid/LibraryGrid.js` and copy the fields of an existing entry.

### Commercial tools and services

Commercial tools are welcome where they help readers, as long as the guides stay neutral and useful to people who never buy anything.

A commercial tool doesn't get its own page. Add it instead as an entry in the **Commercial tooling** section on the overview page of the topic it helps with, for example a reporting service under *Reporting Test Results*. Not sure which topic fits? Ask in an issue first.

- If the overview page has no Commercial tooling section yet, add one at the end of the page.
- If the topic has no overview page yet, add a `05-overview.md` to its folder. This is the one new page that doesn't need an issue first. Use this as a start:

  ```markdown
  ---
  sidebar_label: Overview
  title: Reporting Test Results
  description: What this section covers and which pages are in it.
  tags: [reporting, overview]
  content_type: explanation
  status: current
  applicable_versions: version-independent
  ---

  One or two sentences on what this section covers and which pages are in it.

  ## Commercial tooling

  ### Tool Name
  ...
  ```

- Keep entries in alphabetical order by tool name.

Keep an entry short:

```markdown
### Tool Name

One or two sentences on what the tool does and how it works with Robot Framework,
for example through a library or a listener (a plugin that receives events while tests run).
Free tier: none. (Or: what it includes and its main limits.)
[Documentation](https://example.com/docs/robot-framework)
```

The rest of the guide stays vendor-neutral. It can point to the Commercial tooling section, but not to a single product.

Readers trust these guides because they don't try to sell anything. The rules below keep it that way, for every entry or mention of a commercial tool:

- **Open source first.** If a task can be done with free or open source tools, the guide shows that way. If there is no open source way, the guide describes the kind of tool needed (for example "a cloud service with real phones to test on") and points to the Commercial tooling section.
- **State the free tier.** Each entry says whether a free tier exists and what its main limits are.
- **Name the category in guides.** Outside the Commercial tooling section, describe the kind of tool instead of naming a single vendor.
- **Stay factual.** Describe what the tool does and when it fits, in your own words. Leave out superlatives ("the best", "the only", "industry-leading"), claims you can't back up, and marketing text.
- **Inform, don't sell.** Leave out sign-up buttons, trial offers, discount codes, links that earn you a commission, and tracking parameters in URLs.
- **Link to documentation.** Link to the tool's documentation on using it with Robot Framework, or to its source code, rather than a landing or pricing page. Public documentation is required for an entry.
- **Examples must run for everyone.** Code examples in the guides run without a paid account. Examples for a commercial tool belong in that tool's own documentation.
- **Text only.** Entries are plain text: no logos, banners or product screenshots.

### Disclose your interest

If you work for, own, sell, or otherwise benefit from a tool you write about, say so in the pull request description. The checklist there has a line for it.
This doesn't block the contribution: vendors and maintainers often know their tools best.
It helps reviewers check the content for neutrality.

## Pull requests

- Keep one topic per pull request.
- Describe what changed and why. Link the issue if there is one; a small fix doesn't need one.
- Make sure `npm run build` passes and your examples run, or follow the exception under [Code examples](#code-examples).
- Add screenshots for visual changes.

We review pull requests in our free time, so a review can take a while. If nothing happens for two weeks, a friendly comment on the pull request helps.

We decide whether content fits the guides, and we may ask for changes or decline a contribution.
We can also remove content later through a pull request, for example when a tool is no longer maintained, a product is discontinued, its terms change, or the text turns out to be promotional.
