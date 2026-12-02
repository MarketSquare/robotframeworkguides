---
sidebar_position: 6
sidebar_label: Orangebeard
title: Orangebeard
---

[Orangebeard](https://orangebeard.io/en/) is a test reporting and analysis platform. It collects test results from Robot Framework and other test tools in one place, in real time, and helps you find out why tests fail.

![Orangebeard project dashboard](https://orangebeard.io/wp-content/uploads/2026/12/rf-project.png)

## 🔍 Key features

### Reporting
- **Interactive dashboard:** From multi-project workspace level, all the way down to test logs.
- **Real Time results:** Collects results as your tests run, not after it's done, so defects can be investigated before the test run finishes.
- **Full detail and history:** suites, tests, keywords as nested steps, log messages and attachments such as screenshots.
- **Compare runs or tests:** See what changed or caused a problem.
- **Collaboration:** assign test runs to team members, analyze defects, share links.

![A failed Robot Framework test with keyword steps, logs and a screenshot](https://orangebeard.io/wp-content/uploads/2026/12/rf_test-detail-1.png)

### Insights and history
- **Overviews:** see the state of each test set, project, or group of projects (workspace), including how failures are distributed over defect types.
- **Test history:** every test shows its recent executions, so you can spot new failures, ongoing failures and flaky tests.
- **Duration deviations:** executions that are noticeably faster or slower than before are marked.

![Test history bar showing passed and failed executions and their defect types](https://orangebeard.io/wp-content/uploads/2026/12/rf_run_insight.png)

### Automated defect analysis
Failure clusters are identified and analyzed by combining historical analyses with (optional) agentic AI analysis. With the agent enabled, Orangebeard also investigates failures that cannot be resolved from earlier analyses. It looks at logs, attachments and test history, and explains its conclusion with a confidence score.

### Searchable, and queryable by AI agents (MCP)
Filter test runs by test set, description or defect type, or find failing tests with similar logging.

Orangebeard also has a read-only [MCP server](https://docs.orangebeard.io/features/mcp-server). Connect your own AI agent, such as a coding assistant, or use Orangebeard's assistant and ask questions like:

> Which test runs in the Orangebeard project `my-project` failed today, and what went wrong?

Or let your agent monitor the test steps in the pipeline and start defect analysis and resolution the moment a test fails.

With Orangebeard, your agents can find failures, read logs and screenshots, inspect the history of a test and look up how similar failures were analyzed before.

### Audit trail
Test results are stored centrally, instead of in `output.xml` files and build artifacts that get cleaned up. Test history and defect analyses are retained, earlier revisions of a defect analysis are kept together with their authors, and test runs can be exported to PDF as evidence for an audit.

## 🚀 Getting started

Create a free account at https://app.orangebeard.io to set up an organization, your first project and an access token.

## Installing the RobotFramework integration

```bash
pip install orangebeard-robotframework
```

Requires Robot Framework 6.1.1 or higher.

## ⚙️ Configure

Create a file named `orangebeard.json` in your working directory or one of its parent directories:

```json title="orangebeard.json"
{
  "endpoint": "https://app.orangebeard.io/{ORGANIZATION}",
  "project": "{PROJECT}",
  "testset": "Robot Framework Tests"
}
```

Provide the token as an environment variable, so that it does not end up in version control:

```bash
export ORANGEBEARD_TOKEN="{ACCESS_TOKEN}"
```

## ▶️ Run

Register the listener when you run your tests:

```bash
robot --listener orangebeard_robotframework.listener ./tests
```

## 🎬 Video

<iframe width="560" height="315" src="https://www.youtube-nocookie.com/embed/GWEtrC8ytK0" title="Connecting Robot Framework to Orangebeard" frameBorder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowFullScreen></iframe>

## 📖 Quick links
- [Website](https://orangebeard.io)
- [Documentation](https://docs.orangebeard.io)
- [Connecting Robot Framework](https://docs.orangebeard.io/connecting-test-tools/robot-framework)
- [Listener on GitHub](https://github.com/orangebeard-io/robotframework-listener)
