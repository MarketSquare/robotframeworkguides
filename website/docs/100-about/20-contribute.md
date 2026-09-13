---
sidebar_label: How to contribute
title: How to contribute
description: How to set up this Docusaurus site locally, what belongs in these Guides versus the User Guide or RFCP Syllabus, and the editorial rules a new page must follow.
tags: [contributing]
content_type: how-to
status: current
applicable_versions: version-independent
---

This page is for anyone who wants to fix or add a page to Robot Framework
Guides — whether that means running the site locally, or understanding what
belongs here at all. If you only want to know who maintains this project, see
[About RF Guides](/docs/about/about_us) instead.

## Quickstart

This documentation project is powered by [Docusaurus](https://docusaurus.io/) and maintained on [GitHub](https://github.com/MarketSquare/robotframeworkguides)

The basic steps to contribute to the project are:
- Fork the project on GitHub
- Clone the repository locally
- Install the project dependencies via `npm install`
- Update existing documentation files with the new content or add new files
- Run [Development Server](https://docusaurus.io/docs/installation#running-the-development-server) to see changes in real time on [localhost](http://localhost:3000)
- Build static html files with `npm run build`
- Test the build locally with `npm run serve`
- Commit the changes to the repository
- Push the changes to GitHub (only the changed .md files and other static files - **Do Not push the built .html files**)
- Build and Deployment will be handled by GitHub Actions


## What belongs in the Guides

Robot Framework has three large bodies of documentation. Knowing which one owns
a topic saves you from writing something that already exists elsewhere — and
from having to maintain it twice.

| Resource | What it does |
|---|---|
| [**User Guide**](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html) | Explains Robot Framework's behaviour and interfaces. The normative reference. |
| [**RFCP Syllabus**](https://robotframework.org/robotframework-RFCP-syllabus) | Defines the learning objectives and scope of the certification. |
| **These Guides** | Help people **learn and apply** Robot Framework and its ecosystem, through practical instruction and explanation. |

### Four purposes, and which ones are ours

Documentation serves four distinct purposes, and mixing them in one page is the
most common reason a page is hard to read:

| Purpose | The reader wants | Written here? |
|---|---|---|
| **Tutorial** | To learn through a guided experience | ✅ |
| **How-to guide** | To achieve a specific goal | ✅ |
| **Explanation** | To understand a concept or a trade-off | ✅ |
| **Reference** | To look up precise details | ❌ — link to the User Guide or the library's own docs |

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

## GitHub Repository

### Branches

There are two branches in the project:

- `main` is the default branch and is used to maintain the documentation
- `gh-pages` is only used for the deployment of the `.html` documentation to GitHub Pages

### Folders

#### Docs

Docs are written in Markdown and are stored [here](https://github.com/MarketSquare/robotframeworkguides/tree/main/website/docs)

The following attributes customize the page — its title and the label shown in
the sidebar:

```
---
sidebar_label: How to contribute
title: How to contribute
---
```

### Where a page appears in the sidebar

The sidebar is generated from the folder tree. **Order comes from number
prefixes** on file and folder names, in steps of ten:

```
docs/
├── 10-start-here/
│   ├── _category_.json          ← the section's label
│   ├── 10-what-is-robot-framework.mdx
│   ├── 20-install.mdx
│   └── 40-editors/
│       ├── _category_.json
│       ├── index.mdx            ← opens when the category label is clicked
│       └── 10-vscode.mdx
└── 20-authoring/
```

Docusaurus strips the prefix from the id, title, label and **URL**, so
`10-start-here/20-install.mdx` is served at `/docs/start-here/install`.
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

### Static Files (e.g. images)

Static files (like images) are stored in the `website/static` folder [here](https://github.com/MarketSquare/robotframeworkguides/tree/main/website/static)  
They will be automatically included in the build and will be accessible via the `/` path (e.g. images are accessible via `/img/robotframeworkguides_logo.png`)

## Updating Documentation

### Run the development server

- Go to directory containing the `package.json` file
- Download dependencies via `npm install`
- Run the development server via `npm run start`
- Open the browser and navigate to `http://localhost:3000`
- Make changes to the documentation files and check the changes in real time

Changes are visible in real time in the browser.  
![Development Server](/img/contribute/dev_server.png)


### Create Build and Push

- Run the build via `npm run build`
- Test the build locally with `npm run serve`
- Open the browser and navigate to `http://localhost:3000` to see the build
- Commit the changes to the repository
- Push the changes to GitHub (only the changed .md files and other static files - **Do Not push the built .html files**)
