---
sidebar_label: Allure
title: Allure
description: Overview of Allure Report, a multi-language test report tool, for teams choosing how to visualize Robot Framework results.
tags: [reporting, allure]
content_type: how-to
status: draft
applicable_versions: version-independent
---
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

This page is for teams deciding how to report Robot Framework results who are considering [Allure Report](https://allurereport.org/): a flexible, lightweight, multi-language test report tool. Choose it if you want a neat, browsable web report shared across teams and tools beyond Robot Framework alone (Allure supports many test frameworks with a consistent report format), rather than a Robot-Framework-specific report or a database-backed trend dashboard.

It is integrated with Robot Framework via the [`allure-robotframework`](https://github.com/allure-framework/allure-python) listener:

```
pip install allure-robotframework
```

Run your suite with the listener enabled, optionally passing the results directory as the listener argument:

```
robot --listener allure_robotframework:allure-results ./tests
```

A detailed integration guide is available on the official website: https://allurereport.org/docs/robotframework/

:::note[Page status]
This page is a stub — it points to the official integration guide rather than walking through setup itself. If you need step-by-step installation, follow the [official Allure Robot Framework guide](https://allurereport.org/docs/robotframework/) directly.
:::

## Where to go next

Comparing reporting options? See the other tools in this section: [Report Portal](/docs/reporting/report_portal) (AI-powered dashboard), [Robot Framework Dashboard](/docs/reporting/robot_framework_dashboard) (multi-run trend analysis), [Robot Framework Metrics](/docs/reporting/robot_framework_metrics) (standalone HTML report), and [Grafana](/docs/reporting/grafana) (time-series visualization).