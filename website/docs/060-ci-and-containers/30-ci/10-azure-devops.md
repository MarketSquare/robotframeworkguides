---
title: Azure DevOps
description: How to run a Robot Framework suite in an Azure DevOps pipeline and publish the results as build artifacts.
tags: [ci, azure-devops]
content_type: how-to
status: current
applicable_versions: "the example runs on a Microsoft-hosted ubuntu-latest agent and pins Python 3.12, and uses UsePythonVersion@0, PublishTestResults@2 and PublishPipelineArtifact@1 (PublishBuildArtifacts@1 still works and is required on Azure DevOps Server)"
---

# Azure DevOps

This page is for Robot Framework users who want to run their suite in an Azure DevOps pipeline. It walks through a minimal `azure-pipelines.yml` that installs dependencies, runs `robot`, and publishes the results as a build artifact.

:::note[Before you start]
This page assumes you have a Robot Framework suite that runs locally. See [Install](/docs/start-here/install).
:::

**Azure DevOps** is a Microsoft platform that provides an end-to-end DevOps toolchain for developing and deploying software. It integrates with most leading tools on the market and is a great option for orchestrating a CI/CD pipeline.

To run **Robot Framework** tests in your Azure DevOps pipeline, you need to have **Python** and **Robot Framework** installed on the agents that execute the pipeline. You can use either Microsoft-hosted agents or set up your own self-hosted agents.

## Setting Up the Pipeline

In Azure DevOps, pipelines are defined using YAML files that specify the steps and jobs to be executed. Below is an example of an Azure DevOps pipeline that runs Robot Framework tests.

### Example of Azure Pipelines YAML for Robot Framework

```yaml showLineNumbers
# azure-pipelines.yml

trigger: none
pr: none

pool:
  vmImage: 'ubuntu-latest'  # Microsoft-hosted agent

jobs:
- job: RunRobotTests
  displayName: 'Run Robot Framework Tests'
  steps:
  
  - task: UsePythonVersion@0
    inputs:
      versionSpec: '3.12'  # Specify the Python version you need
      addToPath: true

  - script: |
      python -m pip install --upgrade pip
      pip install -r requirements.txt
    displayName: 'Install Dependencies'

  - script: |
      echo Running Robot Framework Tests
      robot -d Results --xunit xunit.xml Tests/yourPathToTests..
    displayName: 'Run Robot Framework Tests'
    continueOnError: true

  - task: PublishTestResults@2
    displayName: 'Publish Robot Framework Test Results'
    inputs:
      testResultsFormat: 'JUnit'
      testResultsFiles: 'Results/xunit.xml'
      testRunTitle: 'Robot Framework'
      failTaskOnFailedTests: true
    condition: succeededOrFailed()

  - task: PublishPipelineArtifact@1
    displayName: 'Publish Robot Framework Reports'
    inputs:
      targetPath: 'Results'
      artifact: 'RobotFrameworkReports'
      publishLocation: 'pipeline'
    condition: succeededOrFailed()
```
*Line 6-7:* `pool`: Specifies the agent that will run the pipeline. `vmImage: 'ubuntu-latest'` picks a Microsoft-hosted agent; for your own agents use `name: 'Your Agent Pool'` instead — but see the note below.  
*Line 10:* `job: RunRobotTests`: Defines a job called RunRobotTests.  
*Line 14-17:* `task: UsePythonVersion@0`: Uses a specific version of Python on the agent.  
*Line 19-22:* Installs necessary Python packages from requirements.txt.  
*Line 24-28:* Executes the Robot Framework tests located in the specified test suite and outputs results to the Results directory. `--xunit xunit.xml` additionally writes a JUnit-compatible result file (relative to `-d`, so it lands in `Results/xunit.xml`).  
*Line 30-37:* `task: PublishTestResults@2`: Feeds that file into Azure DevOps so individual test cases show up in the **Tests** tab of the run, with pass/fail counts, durations and failure messages.  
*Line 39-45:* Publishes the `Results` directory as a pipeline artifact, making `log.html` and `report.html` available for download.  

:::tip[Publish results, not just a ZIP]
`PublishBuildArtifacts@1` / `PublishPipelineArtifact@1` only upload files. On their own the **Tests** tab of the run stays empty, and the only way to see what failed is to download the artifact and open `log.html` locally. `PublishTestResults@2` is what populates that tab — Robot Framework's `--xunit` output is in the `JUnit` format the task expects.

`failTaskOnFailedTests: true` also gives the pipeline an honest result: the `robot` step carries `continueOnError: true` so that the reports are still published when tests fail, and this input is what turns a red suite back into a red run.
:::

:::note[`PublishPipelineArtifact@1` vs. `PublishBuildArtifacts@1`]
This page uses `PublishPipelineArtifact@1`, which Microsoft describes as the faster option. `PublishBuildArtifacts@1` is **not** deprecated and remains documented as current — so keeping it is a valid choice, and on **Azure DevOps Server (on-premises)** it is the only choice: "Publish Pipeline Artifacts is not supported in on-premises. Please use Publish Build Artifacts if you're using Azure DevOps Server or TFS 2018" ([PublishPipelineArtifact@1 reference](https://learn.microsoft.com/en-us/azure/devops/pipelines/tasks/reference/publish-pipeline-artifact-v1)). The equivalent on-premises step is:

```yaml
  - task: PublishBuildArtifacts@1
    displayName: 'Publish Robot Framework Reports'
    inputs:
      PathtoPublish: 'Results'
      ArtifactName: 'RobotFrameworkReports'
      publishLocation: 'Container'
    condition: succeededOrFailed()
```
:::

:::caution[UsePythonVersion on self-hosted agents]
`UsePythonVersion@0` only *selects* a Python version, it does not install one: "Downloading python versions is not supported on self-hosted agents", and the task "will fail if no Python versions are found in `Agent.ToolsDirectory`" ([UsePythonVersion@0 reference](https://learn.microsoft.com/en-us/azure/devops/pipelines/tasks/reference/use-python-version-v0)). On a self-hosted pool you therefore have to pre-seed the tool cache under `$AGENT_TOOLSDIRECTORY/Python/{version}/{platform}` yourself, or drop the task and use the Python that is already installed on the agent.
:::

## Next steps

- For task and pipeline reference, see the [Azure Pipelines documentation](https://learn.microsoft.com/en-us/azure/devops/pipelines/).
- Comparing options? See [GitHub Actions](/docs/ci-and-containers/ci/github-actions), [GitLab](/docs/ci-and-containers/ci/gitlab), and [Jenkins](/docs/ci-and-containers/ci/jenkins), or browse all [CI Systems](/docs/ci-and-containers/ci).
- To run tests in a container instead of installing dependencies on the agent, see [Docker Images for Robot Framework](/docs/ci-and-containers/docker).