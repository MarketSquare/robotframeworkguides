---
title: GitHub Actions
description: How to run a Robot Framework web test suite in GitHub Actions, publish results, and rerun failed tests automatically.
tags: [ci, github-actions]
content_type: how-to
status: current
applicable_versions: "example pins robotframework==7.4.2 on Python 3.12, with actions/checkout@v7, actions/setup-python@v7 and actions/upload-artifact@v7 (all node24)"
---

# GitHub Actions

This guide is for Robot Framework users who already have a web test suite running locally and want to run it automatically in a GitHub Actions workflow, including publishing results and rerunning failed tests.

:::note[Before you start]
This page assumes you have a Robot Framework suite that runs locally. See [Install](/docs/start-here/install).
:::

## Overview

GitHub Actions is a CI/CD and automation platform integrated into GitHub that allows you to define and manage your build, test, and deployment pipelines. It uses a YAML-based configuration to specify workflows, which are automated processes that are triggered by events in your GitHub repository.

To set up a CI/CD pipeline with GitHub Actions, you need to create a workflow file in the .github/workflows directory of your repository. This file contains the configuration for your workflows.

A workflow is a set of jobs that are executed in a specific order. Jobs are defined as steps that run commands or actions. Jobs can be grouped into different workflows, and their execution can be controlled through dependencies and conditions.

### Key Concepts:

- **Workflows**: Define the automated processes and are triggered by events such as code pushes or pull requests.

- **Jobs**: A set of steps that run on the same runner. Jobs can run in parallel or sequentially based on dependencies.

- **Steps**: Individual tasks within a job. Steps can include commands, scripts, or actions.

- **Actions**: Reusable components that can be used within steps to perform common tasks.

For more details on configuring GitHub Actions workflows, refer to the [GitHub Actions documentation](https://docs.github.com/en/actions).

## Workflow Configuration

```yaml
name: Run Robot Framework Tests

on:
  workflow_dispatch:
  schedule:
    - cron: '0 17 * * *'

jobs:
  test:
    runs-on: macos-latest

    steps:
      - name: Checkout repository
        uses: actions/checkout@v7

      - name: Set up Python
        uses: actions/setup-python@v7
        with:
          python-version: '3.12'

      - name: Install dependencies
        run: |
          python -m pip install --upgrade pip
          # Install additional dependencies if needed
          pip install -r requirements.txt

      - name: Run Robot Framework tests
        id: robot
        env:
          WORK_TOKEN: ${{ secrets.GIT_TOKEN }}
          TZ: Asia/Ho_Chi_Minh
        # continue-on-error lets the workflow reach the upload and gate steps
        # below even when tests fail. The gate step decides the job result.
        continue-on-error: true
        run: |
          status=0
          robot --outputdir results --exclude skip tests/ || status=$?

          if [ "$status" -ne 0 ]; then
              echo "Robot Framework tests failed. Rerunning failed tests..."
              if [ -f results/output.xml ]; then
                  robot --rerunfailed results/output.xml --outputdir results_rerun tests/ || true
                  if [ -f results_rerun/output.xml ]; then
                      # rebot exits non-zero when the merged result still has failures.
                      status=0
                      rebot --output results/output.xml --log results/log.html --report results/report.html --merge results/output.xml results_rerun/output.xml || status=$?
                  else
                      echo "No output.xml file found from rerun. Skipping merge."
                  fi
              else
                  echo "No output.xml file found. Cannot rerun failed tests."
              fi
          fi

          if [ "$status" -eq 0 ]; then
              echo "tests-failed=false" >> "$GITHUB_OUTPUT"
          else
              echo "tests-failed=true" >> "$GITHUB_OUTPUT"
          fi
          echo "Script execution completed"

      - name: Upload artifact
        if: always()
        uses: actions/upload-artifact@v7
        with:
          path: ./results
          name: robot-test-results
          retention-days: 3

      - name: Fail the job if tests are still failing
        if: steps.robot.outputs.tests-failed == 'true'
        run: |
          echo "::error::Robot Framework still reports failing tests after the rerun. See the robot-test-results artifact."
          exit 1
```

:::caution[Make the job actually fail]
`continue-on-error: true` on a test step swallows the result: without the final gate step the job stays green no matter how red the suite is. The same is true of a plain `if ! robot ...; then ... fi` — an `if` statement returns `0` in both branches, so the shell exits successfully even though every test failed.

The version above therefore records the outcome in a step output (`tests-failed`) and re-raises it in a last step. `rebot --merge` is the source of truth after a rerun: it exits non-zero when the *merged* result still contains failures, so a test that passes on the second attempt no longer fails the job. If you would rather not have flaky reruns hide real failures, drop the rerun block and let `robot` decide on its own.
:::

## Explanation of Workflow Steps

1. **Checkout Repository**:
   - This step uses `actions/checkout` to check out the repository code.

2. **Set Up Python**:
   - This step sets up Python version 3.12 using `actions/setup-python`.

3. **Install Dependencies**:
   - Upgrades pip and installs the dependencies specified in `requirements.txt`.

    ```requirements.txt
    requests==2.34.2
    robotframework==7.4.2
    robotframework-appiumlibrary==3.2.1
    robotframework-jsonlibrary==0.5
    robotframework-pythonlibcore==4.6.0
    robotframework-seleniumlibrary==6.9.0
    robotframework-tidy==4.18.0
    selenium==4.49.0
    ```

    :::note[These pins are a snapshot, not a recommendation]
    Pinning is the right habit for CI — an unpinned install turns every run into a lottery — but the numbers above are only the versions that were current when this page was written. Generate your own set from a working environment (`pip freeze > requirements.txt`) and raise it deliberately.

    Note that the pins and the `python-version` above belong together. Older Robot Framework releases restrict which Python versions you can use, and they also lack syntax that today's guides assume, such as `WHILE`, `TRY/EXCEPT` and `VAR`. If you copy an old pin set, you silently inherit its Python ceiling too.
    :::

4. **Run Robot Framework Tests**:
   - Executes Robot Framework tests and handles test results. If tests fail, it reruns the failed tests and merges results if necessary. The outcome is recorded in the `tests-failed` step output rather than failing the step directly, so that the artifact upload still runs.

5. **Upload Artifact**:
   - Uses `actions/upload-artifact` to upload test results for further analysis or archival. `if: always()` makes sure the reports are uploaded on failing runs too — which is when you need them most. The results are retained for 3 days.

6. **Fail the Job if Tests Are Still Failing**:
   - Re-raises the recorded outcome so a red suite produces a red check. Without this step the workflow would report success no matter what the tests did — see the caution above.

## Triggering the Workflow

- **Manual Trigger**: You can manually trigger this workflow using the GitHub Actions interface.
- **Scheduled Trigger**: The workflow is also scheduled to run daily at 17:00 (UTC).

## Secrets

Ensure that the following secrets are set in your GitHub repository settings for the workflow to function properly:
- `GIT_TOKEN`

## Next steps

- For workflow syntax, triggers, and runners beyond what's shown here, see the [GitHub Actions documentation](https://docs.github.com/en/actions).
- Comparing options? See [GitLab](/docs/ci-and-containers/ci/gitlab), [Jenkins](/docs/ci-and-containers/ci/jenkins), and [Azure DevOps](/docs/ci-and-containers/ci/azure-devops), or browse all [CI Systems](/docs/ci-and-containers/ci).
- To run tests in a container instead of installing dependencies on the runner, see [Docker Images for Robot Framework](/docs/ci-and-containers/docker).

