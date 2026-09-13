---
sidebar_label: Report Portal
title: Report Portal
description: Overview of Report Portal, an AI-powered test automation dashboard, for teams choosing how to report Robot Framework results.
tags: [reporting, report-portal]
content_type: how-to
status: draft
applicable_versions: version-independent
---
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

This page is for teams deciding how to report Robot Framework results who are considering [Report Portal](https://reportportal.io/): a hosted, AI-powered dashboard for acquiring, aggregating, and analyzing test reports across runs to gauge release health. Choose it when you need a real-time, cross-project reporting service (and are willing to run or subscribe to the Report Portal server), rather than a lightweight, file-based report generated locally.

[Report Portal](https://reportportal.io/) is an AI-powered Test Automation Dashboard to acquire, aggregate and analyze test reports
to ascertain release health.

It is integrated with Robot Framework via a listener [robotframework-reportportal](https://github.com/reportportal/agent-Python-RobotFramework) or via a [python script](https://github.com/reportportal/agent-Python-RobotFramework/blob/master/robotframework_reportportal/post_report.py)

<iframe width="560" height="315" src="https://www.youtube.com/embed/Xci19TAiO50" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe>

## Where to go next

Comparing reporting options? See [Allure](/docs/reporting/allure) for a lightweight, self-hosted alternative, or [Robot Framework Dashboard](/docs/reporting/robot_framework_dashboard) for a report that needs no external service at all. For Report Portal setup details, follow the [robotframework-reportportal](https://github.com/reportportal/agent-Python-RobotFramework) documentation.